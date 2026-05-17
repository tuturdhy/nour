package com.nour.dto;

import com.nour.model.User;
import lombok.Data;
import lombok.AllArgsConstructor;
import lombok.NoArgsConstructor;

@Data @NoArgsConstructor @AllArgsConstructor
class LoginRequest {
    private String name;
    private String password;
}

@Data @NoArgsConstructor @AllArgsConstructor
class SignupRequest {
    private String name;
    private String password;
    private String email;
    private String childName;
    private Integer age;
    private String language;
    private String avatarColor;
}

@Data @AllArgsConstructor
class UserDTO {
    private String id;
    private String name;
    private String email;
    private String childName;
    private Integer age;
    private String language;
    private String avatarColor;
    
    public UserDTO(User user) {
        this.id = user.getId();
        this.name = user.getName();
        this.email = user.getEmail();
        this.childName = user.getChildName();
        this.age = user.getAge();
        this.language = user.getLanguage();
        this.avatarColor = user.getAvatarColor();
    }
}

@Data @NoArgsConstructor @AllArgsConstructor
class AuthResponse {
    private boolean success;
    private String message;
    private String token;
    private UserDTO user;
}