package com.nour.controller;

import com.nour.dto.Dto;
import com.nour.service.GeminiService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class ProfileController {

    private final GeminiService geminiService;

    public ProfileController(GeminiService geminiService) {
        this.geminiService = geminiService;
    }

    // ─── Profile ──────────────────────────────────────────────────────────────

    /**
     * Save or update a child profile. Currently just returns 200.
     * You can extend this to store in a database (e.g. H2, PostgreSQL).
     */
    @PostMapping("/profiles")
    public ResponseEntity<String> saveProfile(@RequestBody Dto.ChildProfileRequest profile) {
        // TODO: persist to database
        return ResponseEntity.ok("Profile saved for " + profile.name());
    }

    // ─── Learning Content ─────────────────────────────────────────────────────

    @PostMapping("/learn/content")
    public Dto.LearningResponse getLearningContent(@RequestBody Dto.LearningRequest request) {
        return geminiService.generateLearningContent(request);
    }

    // ─── Health Check ─────────────────────────────────────────────────────────

    @GetMapping("/health")
    public ResponseEntity<String> health() {
        return ResponseEntity.ok("Nour backend is running 🌟");
    }
}
