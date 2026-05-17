package com.nour.service;

import com.nour.dto.VideoItem;  // ✅ Import du DTO correct
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.util.UriComponentsBuilder;

import java.time.Duration;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

@Service
public class YouTubeService {

    @Value("${youtube.api.key:}")
    private String apiKey;

    private final RestTemplate restTemplate = new RestTemplate();
    private final Map<String, CacheEntry<List<VideoItem>>> videoCache = new ConcurrentHashMap<>();
    private static final Duration CACHE_TTL = Duration.ofMinutes(30);

    public List<VideoItem> searchVideos(String query, String category, int maxResults) {
        String cacheKey = (query != null ? query : "") + ":" + (category != null ? category : "");
        
        CacheEntry<List<VideoItem>> cached = videoCache.get(cacheKey);
        if (cached != null && !cached.isExpired()) {
            return cached.getData();
        }

        try {
            if (apiKey == null || apiKey.isEmpty() || apiKey.equals("YOUR_YOUTUBE_API_KEY")) {
                return getFallbackVideos();
            }

            String url = UriComponentsBuilder
                .fromHttpUrl("https://www.googleapis.com/youtube/v3/search")
                .queryParam("part", "snippet")
                .queryParam("q", query != null ? query : "educational videos")
                .queryParam("type", "video")
                .queryParam("maxResults", Math.min(maxResults, 10))
                .queryParam("key", apiKey)
                .build()
                .toUriString();

            ResponseEntity<Map> response = restTemplate.exchange(url, HttpMethod.GET, null, Map.class);
            List<VideoItem> videos = parseApiResponse(response.getBody());
            
            if (!videos.isEmpty()) {
                videoCache.put(cacheKey, new CacheEntry<>(videos));
            }
            return videos;

        } catch (Exception e) {
            System.err.println("⚠️ YouTube API error: " + e.getMessage());
            return getFallbackVideos();
        }
    }

    @SuppressWarnings("unchecked")
    private List<VideoItem> parseApiResponse(Map<String, Object> body) {
        List<VideoItem> result = new ArrayList<>();
        if (body == null || !body.containsKey("items")) return result;
        
        List<Map<String, Object>> items = (List<Map<String, Object>>) body.get("items");
        if (items == null) return result;
        
        for (Map<String, Object> item : items) {
            try {
                Map<String, Object> snippet = (Map<String, Object>) item.get("snippet");
                Map<String, Object> id = (Map<String, Object>) item.get("id");
                
                if (snippet == null || id == null) continue;
                
                String videoId = (String) id.get("videoId");
                if (videoId == null) continue;
                
                String title = (String) snippet.get("title");
                String channel = (String) snippet.get("channelTitle");
                
                String thumbUrl = "";
                Map<String, Object> thumbnails = (Map<String, Object>) snippet.get("thumbnails");
                if (thumbnails != null) {
                    Map<String, Object> high = (Map<String, Object>) thumbnails.get("high");
                    if (high != null) {
                        thumbUrl = (String) high.get("url");
                    }
                }
                
                result.add(new VideoItem(
                    UUID.randomUUID().toString(),  // id unique
                    title != null ? title : "Vidéo",
                    channel != null ? channel : "Chaîne",
                    thumbUrl,
                    videoId,
                    "00:00",
                    "education",
                    1.0
                ));
            } catch (ClassCastException e) {
                System.err.println("⚠️ Parse error: " + e.getMessage());
                continue;
            }
        }
        return result;
    }

    private List<VideoItem> getFallbackVideos() {
        return Arrays.asList(
            new VideoItem("1", "Apprendre les couleurs 🎨", "Nour Edu", 
                "https://img.youtube.com/vi/dQw4w9WgXcQ/hqdefault.jpg", 
                "dQw4w9WgXcQ", "05:30", "education", 1.0),
            new VideoItem("2", "Compter jusqu'à 10 🔢", "Nour Edu",
                "https://img.youtube.com/vi/jNQXAC9IVRw/hqdefault.jpg",
                "jNQXAC9IVRw", "04:15", "education", 1.0),
            new VideoItem("3", "Histoire du soir 🌙", "Nour Edu",
                "https://img.youtube.com/vi/9bZkp7q19f0/hqdefault.jpg",
                "9bZkp7q19f0", "08:20", "education", 1.0)
        );
    }

    private static class CacheEntry<T> {
        private final T data;
        private final long expiryTime;
        public CacheEntry(T data) {
            this.data = data;
            this.expiryTime = System.currentTimeMillis() + CACHE_TTL.toMillis();
        }
        public T getData() { return data; }
        public boolean isExpired() { return System.currentTimeMillis() > expiryTime; }
    }
}
