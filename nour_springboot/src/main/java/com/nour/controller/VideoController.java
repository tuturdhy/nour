package com.nour.controller;

import com.nour.dto.VideoItem;
import com.nour.service.YouTubeService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/videos")
@CrossOrigin(origins = "*")
public class VideoController {

    @Autowired
    private YouTubeService youTubeService;

    @GetMapping("/search")
    public ResponseEntity<List<VideoItem>> searchVideos(
            @RequestParam(required = false) String query,
            @RequestParam(required = false) String category) {
        
        String searchQuery = query != null ? query : "educational videos for children";
        String videoCategory = category != null ? category : "education";
        
        List<VideoItem> videos = youTubeService.searchVideos(
            searchQuery,
            videoCategory,
            10
        );
        
        return ResponseEntity.ok(videos);
    }
}
