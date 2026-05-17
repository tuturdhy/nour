package com.nour.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.nour.dto.Dto;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.util.*;

@Service
public class GeminiService {

    private static final Logger log = LoggerFactory.getLogger(GeminiService.class);

    @Value("${gemini.api.key}")
    private String apiKey;

    @Value("${gemini.api.url}")
    private String apiUrl;

    private final RestTemplate restTemplate = new RestTemplate();
    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * Sends a chat message to Gemini and returns the AI response.
     */
    public String chat(Dto.ChatRequest request) {
        try {
            String systemPrompt = buildSystemPrompt(request.childProfile());
            String conversationContext = buildConversationContext(request.history());
            String fullPrompt = systemPrompt + "\n\n" + conversationContext + "\nالطفل: " + request.message() + "\nnour:";

            Map<String, Object> body = buildGeminiRequest(fullPrompt);

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);

            String url = apiUrl + "?key=" + apiKey;
            HttpEntity<Map<String, Object>> entity = new HttpEntity<>(body, headers);

            ResponseEntity<String> response = restTemplate.postForEntity(url, entity, String.class);

            if (response.getStatusCode() == HttpStatus.OK && response.getBody() != null) {
                return extractGeminiText(response.getBody());
            }
        } catch (Exception e) {
            log.error("Gemini API error: {}", e.getMessage());
        }
        return getFallbackResponse(request.childProfile());
    }

    /**
     * Generates educational content for a specific topic.
     */
    public Dto.LearningResponse generateLearningContent(Dto.LearningRequest request) {
        try {
            String childName = String.valueOf(request.childProfile().getOrDefault("name", "الطفل"));
            int childAge = Integer.parseInt(String.valueOf(request.childProfile().getOrDefault("age", "6")));
            boolean hasAutism = Boolean.parseBoolean(String.valueOf(request.childProfile().getOrDefault("hasAutism", "false")));

            String prompt = String.format("""
                    أنت نور، مساعد تعليمي للأطفال. اشرح موضوع "%s" لطفل اسمه %s عمره %d سنوات.
                    %s
                    اجعل الشرح:
                    - بسيطاً وممتعاً
                    - مع مثال واحد واضح
                    - مناسب لعمره
                    
                    أجب بتنسيق JSON: {"content": "الشرح هنا", "activity": "نشاط تفاعلي يمكن عمله"}
                    """,
                    request.topic(), childName, childAge,
                    hasAutism ? "الطفل لديه توحد، فاستخدم لغة بسيطة جداً وتعليمات واضحة." : "");

            Map<String, Object> body = buildGeminiRequest(prompt);
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            String url = apiUrl + "?key=" + apiKey;
            HttpEntity<Map<String, Object>> entity = new HttpEntity<>(body, headers);
            ResponseEntity<String> response = restTemplate.postForEntity(url, entity, String.class);

            if (response.getStatusCode() == HttpStatus.OK && response.getBody() != null) {
                String text = extractGeminiText(response.getBody());
                // Try to parse as JSON
                try {
                    // Strip markdown fences if any
                    text = text.replaceAll("```json", "").replaceAll("```", "").trim();
                    JsonNode node = objectMapper.readTree(text);
                    return new Dto.LearningResponse(
                            node.path("content").asText(""),
                            node.path("activity").asText("")
                    );
                } catch (Exception ex) {
                    return new Dto.LearningResponse(text, "");
                }
            }
        } catch (Exception e) {
            log.error("Gemini learning content error: {}", e.getMessage());
        }
        return new Dto.LearningResponse("", "");
    }

    // ─── Private Helpers ──────────────────────────────────────────────────────

    private String buildSystemPrompt(Map<String, Object> profile) {
        String name = String.valueOf(profile.getOrDefault("name", "الطفل"));
        Object ageObj = profile.getOrDefault("age", 6);
        int age = (ageObj instanceof Number) ? ((Number) ageObj).intValue() : Integer.parseInt(String.valueOf(ageObj));
        String lang = String.valueOf(profile.getOrDefault("language", "ar"));
        boolean hasAutism = Boolean.parseBoolean(String.valueOf(profile.getOrDefault("hasAutism", "false")));
        String level = String.valueOf(profile.getOrDefault("cognitiveLevel", "beginner"));
        List<?> interests = (List<?>) profile.getOrDefault("interests", Collections.emptyList());
        List<?> goals = (List<?>) profile.getOrDefault("learningGoals", Collections.emptyList());

        String langInstruction = switch (lang) {
            case "en" -> "Always respond in English.";
            case "fr" -> "Réponds toujours en français.";
            default -> "تحدث دائماً باللغة العربية الفصحى البسيطة.";
        };

        return String.format("""
                أنت "نور"، مساعد ذكي وودود مخصص للأطفال الصغار.
                
                معلومات الطفل:
                - الاسم: %s
                - العمر: %d سنوات
                - المستوى المعرفي: %s
                - الاهتمامات: %s
                - أهداف التعلم: %s
                %s
                
                قواعد مهمة جداً:
                1. %s
                2. استخدم كلمات بسيطة مناسبة لعمر %d سنوات
                3. كن دافئاً، مشجعاً، وإيجابياً دائماً
                4. اجعل ردودك قصيرة (2-3 جمل)
                5. استخدم الرموز التعبيرية باعتدال 😊
                6. لا تذكر أبداً محتوى غير مناسب للأطفال
                7. إذا سألك الطفل عن شيء ضار أو غير مناسب، انتقل بلطف لموضوع آخر
                %s
                """,
                name, age, level,
                interests.isEmpty() ? "متنوعة" : String.join(", ", interests.stream().map(Object::toString).toList()),
                goals.isEmpty() ? "التعلم العام" : String.join(", ", goals.stream().map(Object::toString).toList()),
                hasAutism ? "- الطفل لديه توحد: استخدم جملاً قصيرة جداً، وتعليمات خطوة بخطوة، وتجنب التعقيد" : "",
                langInstruction,
                age,
                hasAutism ? "8. كن واضحاً ومباشراً، تجنب الاستعارات والكنايات" : "");
    }

    private String buildConversationContext(List<Map<String, Object>> history) {
        if (history == null || history.isEmpty()) return "";
        StringBuilder sb = new StringBuilder("سجل المحادثة السابقة:\n");
        int start = Math.max(0, history.size() - 6); // last 6 messages
        for (int i = start; i < history.size(); i++) {
            Map<String, Object> msg = history.get(i);
            boolean isUser = Boolean.parseBoolean(String.valueOf(msg.getOrDefault("isUser", "false")));
            String text = String.valueOf(msg.getOrDefault("text", ""));
            sb.append(isUser ? "الطفل: " : "nour: ").append(text).append("\n");
        }
        return sb.toString();
    }

    private Map<String, Object> buildGeminiRequest(String prompt) {
        Map<String, Object> textPart = Map.of("text", prompt);
        Map<String, Object> content = Map.of("parts", List.of(textPart));
        Map<String, Object> generationConfig = Map.of(
                "temperature", 0.7,
                "maxOutputTokens", 512,
                "topK", 40,
                "topP", 0.95
        );
        return Map.of("contents", List.of(content), "generationConfig", generationConfig);
    }

    private String extractGeminiText(String responseBody) throws Exception {
        JsonNode root = objectMapper.readTree(responseBody);
        return root.path("candidates")
                .get(0)
                .path("content")
                .path("parts")
                .get(0)
                .path("text")
                .asText("عذراً، لم أفهم ذلك. هل يمكنك المحاولة مرة أخرى؟");
    }

    private String getFallbackResponse(Map<String, Object> profile) {
        String name = String.valueOf(profile.getOrDefault("name", ""));
        String lang = String.valueOf(profile.getOrDefault("language", "ar"));
        return switch (lang) {
            case "en" -> "Sorry " + name + ", I couldn't connect right now. Please try again!";
            case "fr" -> "Désolé " + name + ", je ne peux pas me connecter maintenant. Réessaie !";
            default -> "عذراً يا " + name + "، لم أستطع الاتصال الآن. هل تريد المحاولة مرة أخرى؟";
        };
    }
}
