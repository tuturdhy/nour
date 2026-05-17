package com.nour.controller;

import com.nour.dto.Dto;
import com.nour.service.GeminiService;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/chat")
public class ChatController {

    private final GeminiService geminiService;

    public ChatController(GeminiService geminiService) {
        this.geminiService = geminiService;
    }

    @PostMapping("/message")
    public Dto.ChatResponse sendMessage(@RequestBody Dto.ChatRequest request) {
        String reply = geminiService.chat(request);
        return new Dto.ChatResponse(reply);
    }
}
