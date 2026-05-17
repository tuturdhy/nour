package com.nour.dto;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

@Data @NoArgsConstructor @AllArgsConstructor
public class SignupRequest {
    private String name;
    private String password;
    private String email;
    private String childName;
    private Integer age;
    private String language;
    private String avatarColor;
}
