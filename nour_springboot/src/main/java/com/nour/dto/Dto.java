package com.nour.dto;

import java.util.List;
import java.util.Map;

// ─── Chat ─────────────────────────────────────────────────────────────────────

public class Dto {

    public record ChatRequest(
            String message,
            Map<String, Object> childProfile,
            List<Map<String, Object>> history
    ) {}

    public record ChatResponse(String reply) {}

    // ─── Video ────────────────────────────────────────────────────────────────

    public record VideoResponse(
            String id,
            String title,
            String channelName,
            String thumbnailUrl,
            String videoId,
            String duration,
            String category,
            double safetyScore
    ) {}

    // ─── Child Profile ────────────────────────────────────────────────────────

    public record ChildProfileRequest(
            String id,
            String name,
            int age,
            String language,
            List<String> interests,
            String cognitiveLevel,
            boolean hasAutism,
            List<String> calmingThings,
            List<String> anxietyTriggers,
            List<String> learningGoals,
            String avatarColor
    ) {}

    // ─── Learning Content ─────────────────────────────────────────────────────

    public record LearningRequest(
            Map<String, Object> childProfile,
            String topic
    ) {}

    public record LearningResponse(String content, String activity) {}
}
