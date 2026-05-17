package com.nour.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.nour.dto.Dto;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.util.UriComponentsBuilder;

import java.util.*;

@Service
public class YouTubeService {

    private static final Logger log = LoggerFactory.getLogger(YouTubeService.class);

    @Value("${youtube.api.key}")
    private String apiKey;

    @Value("${youtube.api.url}")
    private String apiBaseUrl;

    private final RestTemplate restTemplate = new RestTemplate();
    private final ObjectMapper objectMapper = new ObjectMapper();

    // Safe, known educational channels (whitelist)
    private static final List<String> SAFE_CHANNELS_AR = List.of(
            "UCDqEqGnT9GFxLCcbEgFRxOQ", // قناة براعم
            "UCimCOHbvPsIJz0FmGKhpDKg", // أغنية الأطفال
            "UCbmNph6atAoGfqLoCL_duAg"  // Mawhiba
    );

    private static final List<String> SAFE_CHANNELS_EN = List.of(
            "UCBcRF18a7Qf58cCRy5xuWwQ", // National Geographic Kids
            "UC3yYBe_JNWUFa1CjrL5QLUA", // PBS Kids
            "UCpuolYnDNqHkB7GNfYU0cPg"  // Cocomelon
    );

    /**
     * Search YouTube for child-safe educational videos.
     */
    public List<Dto.VideoResponse> searchVideos(
            int childAge, String language, List<String> interests,
            boolean hasAutism, String category, String query) {

        try {
            String searchQuery = buildSearchQuery(childAge, language, interests, category, query);
            String url = UriComponentsBuilder.fromHttpUrl(apiBaseUrl + "/search")
                    .queryParam("part", "snippet")
                    .queryParam("q", searchQuery)
                    .queryParam("type", "video")
                    .queryParam("safeSearch", "strict")            // ← Strict safe search
                    .queryParam("videoEmbeddable", "true")
                    .queryParam("videoDuration", childAge <= 6 ? "short" : "medium") // short = <4min
                    .queryParam("relevanceLanguage", language)
                    .queryParam("maxResults", 15)
                    .queryParam("key", apiKey)
                    .build()
                    .toUriString();

            String response = restTemplate.getForObject(url, String.class);
            if (response == null) return fallbackVideos(language);

            List<Dto.VideoResponse> videos = parseYouTubeResponse(response, childAge, hasAutism);
            return videos.isEmpty() ? fallbackVideos(language) : videos;

        } catch (Exception e) {
            log.error("YouTube API error: {}", e.getMessage());
            return fallbackVideos(language);
        }
    }

    // ─── Private Helpers ──────────────────────────────────────────────────────

    private String buildSearchQuery(int age, String lang, List<String> interests,
                                     String category, String query) {
        if (query != null && !query.isBlank()) return query + " للأطفال";

        List<String> safeKeywords = new ArrayList<>();

        if (category != null) {
            safeKeywords.add(switch (category) {
                case "science" -> lang.equals("ar") ? "علوم أطفال" : "science kids";
                case "stories" -> lang.equals("ar") ? "قصص أطفال" : "children stories";
                case "songs" -> lang.equals("ar") ? "أناشيد أطفال" : "kids songs";
                case "animals" -> lang.equals("ar") ? "حيوانات للأطفال" : "animals for kids";
                case "math" -> lang.equals("ar") ? "رياضيات أطفال" : "math for kids";
                default -> lang.equals("ar") ? "تعليمي للأطفال" : "educational for kids";
            });
        } else if (!interests.isEmpty()) {
            String interest = interests.get(0);
            safeKeywords.add(lang.equals("ar") ? interest + " للأطفال" : interest + " for kids");
        } else {
            safeKeywords.add(lang.equals("ar") ? "تعليمي للأطفال" : "educational kids");
        }

        // Age-appropriate suffix
        if (age <= 6) {
            safeKeywords.add(lang.equals("ar") ? "مرحلة رياض الأطفال" : "preschool");
        } else if (age <= 10) {
            safeKeywords.add(lang.equals("ar") ? "ابتدائي" : "primary school");
        }

        return String.join(" ", safeKeywords);
    }

    private List<Dto.VideoResponse> parseYouTubeResponse(String json, int childAge, boolean hasAutism) throws Exception {
        JsonNode root = objectMapper.readTree(json);
        JsonNode items = root.path("items");
        List<Dto.VideoResponse> result = new ArrayList<>();

        for (JsonNode item : items) {
            String videoId = item.path("id").path("videoId").asText("");
            if (videoId.isBlank()) continue;

            JsonNode snippet = item.path("snippet");
            String title = snippet.path("title").asText("");
            String channelName = snippet.path("channelTitle").asText("");
            String thumbnail = snippet.path("thumbnails").path("medium").path("url").asText("");

            // Content filtering
            if (isContentInappropriate(title, channelName)) continue;

            double safetyScore = computeSafetyScore(title, channelName, hasAutism);

            // Get video duration from contentDetails
            String duration = getVideoDuration(videoId);

            String category = inferCategory(title);

            result.add(new Dto.VideoResponse(
                    videoId,
                    title,
                    channelName,
                    thumbnail,
                    videoId,
                    duration,
                    category,
                    safetyScore
            ));

            if (result.size() >= 10) break;
        }

        // Sort by safety score
        result.sort((a, b) -> Double.compare(b.safetyScore(), a.safetyScore()));
        return result;
    }

    private boolean isContentInappropriate(String title, String channel) {
        String combined = (title + " " + channel).toLowerCase();
        List<String> blockedTerms = List.of(
                "violence", "horror", "scary", "fight", "war", "kill", "blood",
                "عنف", "مرعب", "دم", "قتل", "حرب", "رعب", "مخيف",
                "18+", "adult", "mature", "18 years"
        );
        return blockedTerms.stream().anyMatch(combined::contains);
    }

    private double computeSafetyScore(String title, String channel, boolean hasAutism) {
        double score = 0.7; // base score from strict safe-search

        // Boost for known educational channels
        if (SAFE_CHANNELS_AR.contains(channel) || SAFE_CHANNELS_EN.contains(channel)) {
            score += 0.2;
        }

        // Boost for clearly educational titles
        List<String> eduTerms = List.of("تعلم", "learn", "education", "أناشيد", "أطفال", "kids", "children");
        if (eduTerms.stream().anyMatch(t -> title.toLowerCase().contains(t))) {
            score += 0.1;
        }

        return Math.min(1.0, score);
    }

    private String getVideoDuration(String videoId) {
        try {
            String url = UriComponentsBuilder.fromHttpUrl(apiBaseUrl + "/videos")
                    .queryParam("part", "contentDetails")
                    .queryParam("id", videoId)
                    .queryParam("key", apiKey)
                    .build()
                    .toUriString();

            String response = restTemplate.getForObject(url, String.class);
            if (response == null) return "00:00";

            JsonNode root = objectMapper.readTree(response);
            String iso8601 = root.path("items").get(0)
                    .path("contentDetails").path("duration").asText("PT0M0S");

            return parseDuration(iso8601);
        } catch (Exception e) {
            return "00:00";
        }
    }

    private String parseDuration(String iso) {
        // PT5M30S → 05:30
        iso = iso.replace("PT", "");
        int minutes = 0, seconds = 0;
        if (iso.contains("M")) {
            minutes = Integer.parseInt(iso.substring(0, iso.indexOf("M")));
            iso = iso.substring(iso.indexOf("M") + 1);
        }
        if (iso.contains("S")) {
            seconds = Integer.parseInt(iso.replace("S", ""));
        }
        return String.format("%02d:%02d", minutes, seconds);
    }

    private String inferCategory(String title) {
        String t = title.toLowerCase();
        if (t.matches(".*(animal|حيوان|قطة|كلب|أسد).*")) return "animals";
        if (t.matches(".*(number|رقم|عد|math|رياض).*")) return "math";
        if (t.matches(".*(song|نشيد|أغنية|music|موسيق).*")) return "songs";
        if (t.matches(".*(story|قصة|حكاية).*")) return "stories";
        if (t.matches(".*(science|علم|تجرب).*")) return "science";
        return "educational";
    }

    private List<Dto.VideoResponse> fallbackVideos(String lang) {
        return List.of(
                new Dto.VideoResponse(
                        "fallback1",
                        lang.equals("ar") ? "هيا نتعلم الألوان 🎨" : "Let's Learn Colors 🎨",
                        lang.equals("ar") ? "قناة نور التعليمية" : "Nour Educational",
                        "",
                        "dQw4w9WgXcQ",
                        "05:30",
                        "educational",
                        0.95
                )
        );
    }
}
