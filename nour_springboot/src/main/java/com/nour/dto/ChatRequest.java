package com.nour.dto;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import java.util.List;

@Data @NoArgsConstructor @AllArgsConstructor
public class ChatRequest {
    private String message;
    private ChildProfile childProfile;
    private List<ChatMessage> history;
}
