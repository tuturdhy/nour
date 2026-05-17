package com.nour.controller;

import com.nour.dto.Dto;
import com.nour.service.YouTubeService;
import org.springframework.web.bind.annotation.*;

import java.util.Arrays;
import java.util.Collections;
import java.util.List;

@RestController
@RequestMapping("/api/videos")
public class VideoController {

    private final YouTubeService youTubeService;

    public VideoController(YouTubeService youTubeService) {
        this.youTubeService = youTubeService;
    }

    @GetMapping("/search")
    public List<Dto.VideoResponse> searchVideos(
            @RequestParam(defaultValue = "6") int childAge,
            @RequestParam(defaultValue = "ar") String language,
            @RequestParam(defaultValue = "") String interests,
            @RequestParam(defaultValue = "false") boolean hasAutism,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String query) {

        List<String> interestList = interests.isBlank()
                ? Collections.emptyList()
                : Arrays.asList(interests.split(","));

        return youTubeService.searchVideos(childAge, language, interestList, hasAutism, category, query);
    }
}
