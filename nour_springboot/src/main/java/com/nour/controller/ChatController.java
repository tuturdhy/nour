package com.nour.controller;

import com.nour.dto.ChatRequest;
import com.nour.dto.ChatResponse;
import com.nour.service.GeminiService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/chat")
@CrossOrigin(origins = "*")
public class ChatController {

    @Autowired
    private GeminiService geminiService;

    @PostMapping("/message")
    public ResponseEntity<ChatResponse> sendMessage(@RequestBody ChatRequest request) {
        try {
            String reply = geminiService.generateResponse(
                request.getMessage(),
                request.getChildProfile(),
                request.getHistory()
            );
            return ResponseEntity.ok(new ChatResponse(reply, null));
        } catch (Exception e) {
            return ResponseEntity.ok(new ChatResponse(
                "عذراً، حدث خطأ. حاول مرة أخرى!", 
                null
            ));
        }
    }
}
