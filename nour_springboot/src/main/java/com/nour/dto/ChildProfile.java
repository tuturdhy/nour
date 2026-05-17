package com.nour.dto;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import java.util.List;

@Data @NoArgsConstructor @AllArgsConstructor
public class ChildProfile {
    private String id;
    private String name;
    private Integer age;  // ✅ Integer (nullable), pas int
    private String language;
    private List<String> interests;
    private String cognitiveLevel;
    private Boolean hasAutism;  // ✅ Boolean (nullable), pas boolean
    private List<String> calmingThings;
    private List<String> anxietyTriggers;
    private List<String> learningGoals;
    private String avatarColor;
}
