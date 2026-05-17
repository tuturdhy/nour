package com.nour.dto;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

@Data @NoArgsConstructor @AllArgsConstructor
public class VideoItem {
    private String id;
    private String title;
    private String channelName;
    private String thumbnailUrl;
    private String videoId;
    private String duration;
    private String category;
    private Double safetyScore;
    
    public VideoItem(String videoId, String title, String channel, String thumb, String duration) {
        this.id = videoId;
        this.title = title;
        this.channelName = channel;
        this.thumbnailUrl = thumb;
        this.videoId = videoId;
        this.duration = duration;
        this.category = "education";
        this.safetyScore = 1.0;
    }
}
