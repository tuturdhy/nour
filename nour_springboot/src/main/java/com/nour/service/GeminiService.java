package com.nour.service;

import com.nour.dto.ChatMessage;
import com.nour.dto.ChildProfile;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.util.*;

@Service
public class GeminiService {

    @Value("${gemini.api.key:}")
    private String geminiApiKey;

    private final RestTemplate restTemplate = new RestTemplate();

    public String generateResponse(String userMessage, ChildProfile profile, List<ChatMessage> history) {
        // Si pas de clé API, retourner une réponse de fallback
        if (geminiApiKey == null || geminiApiKey.isEmpty() || geminiApiKey.equals("YOUR_GEMINI_API_KEY")) {
            return getFallbackResponse(userMessage, profile);
        }

        try {
            String prompt = buildPrompt(userMessage, profile, history);
            
            String url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=" + geminiApiKey;
            
            Map<String, Object> requestBody = new HashMap<>();
            List<Map<String, Object>> contents = new ArrayList<>();
            Map<String, Object> parts = new HashMap<>();
            parts.put("text", prompt);
            Map<String, Object> content = new HashMap<>();
            content.put("parts", List.of(parts));
            contents.add(content);
            requestBody.put("contents", contents);

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            
            HttpEntity<Map<String, Object>> entity = new HttpEntity<>(requestBody, headers);
            ResponseEntity<Map> response = restTemplate.postForEntity(url, entity, Map.class);
            
            if (response.getBody() != null && response.getBody().containsKey("candidates")) {
                List<Map> candidates = (List<Map>) response.getBody().get("candidates");
                if (!candidates.isEmpty()) {
                    Map content_part = (Map) ((Map) candidates.get(0)).get("content");
                    if (content_part != null && content_part.containsKey("parts")) {
                        List<Map> parts_list = (List<Map>) content_part.get("parts");
                        if (!parts_list.isEmpty()) {
                            return (String) parts_list.get(0).get("text");
                        }
                    }
                }
            }
            return "عذراً، لم أستطع генерير إجابة. حاول مرة أخرى!";
            
        } catch (Exception e) {
            System.err.println("❌ Gemini API error: " + e.getMessage());
            return getFallbackResponse(userMessage, profile);
        }
    }

    private String buildPrompt(String message, ChildProfile profile, List<ChatMessage> history) {
        StringBuilder sb = new StringBuilder();
        sb.append("أنت نور، مساعد ذكي ولطيف للأطفال. ");
        if (profile != null) {
            sb.append("الطفل اسمه ").append(profile.getName())
              .append(" وعمره ").append(profile.getAge()).append(" سنوات. ");
            if (profile.getLanguage() != null) {
                sb.append("لغته ").append(profile.getLanguage()).append(". ");
            }
            if (profile.getHasAutism() != null && profile.getHasAutism()) {
                sb.append("الطفل لديه توحد، استخدم لغة بسيطة وواضحة. ");
            }
        }
        sb.append("أجب بلغة ودودة ومناسبة للأطفال. السؤال: ").append(message);
        return sb.toString();
    }

    private String getFallbackResponse(String message, ChildProfile profile) {
        String name = profile != null && profile.getName() != null ? profile.getName() : "عزيزي";
        return "مرحباً " + name + "! 🌟 أنا هنا لمساعدتك. سؤال رائع! جرب أن تسألني عن الألوان، الأرقام، أو قصة جميلة.";
    }
}
