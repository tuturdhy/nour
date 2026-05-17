package com.nour.dto;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import java.util.List;

@Data @NoArgsConstructor @AllArgsConstructor
public class ChatResponse {
    private String reply;
    private List<String> suggestions;
}
