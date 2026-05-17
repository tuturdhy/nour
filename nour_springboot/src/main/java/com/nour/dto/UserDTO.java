package com.nour.dto;

import com.nour.model.User;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

@Data @NoArgsConstructor @AllArgsConstructor
public class UserDTO {
    private String id;
    private String name;
    private String email;
    private String childName;
    private Integer age;
    private String language;
    private String avatarColor;
    
    public UserDTO(User user) {
        if (user != null) {
            this.id = user.getId();
            this.name = user.getName();
            this.email = user.getEmail();
            this.childName = user.getChildName();
            this.age = user.getAge();
            this.language = user.getLanguage();
            this.avatarColor = user.getAvatarColor();
        }
    }
}
