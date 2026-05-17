// src/main/java/com/nour/model/User.java
package com.nour.model;

import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

@Entity
@Table(name = "users")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class User {
    
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private String id;
    
    @Column(nullable = false, unique = true)
    private String name;              // 👈 Nom d'utilisateur (pour login)
    
    @Column(nullable = false)
    private String password;          // 🔐 Hashé avec BCrypt
    
    @Column
    private String email;             // Optionnel
    
    @Column
    private String childName;         // Nom de l'enfant
    
    @Column
    private Integer age;
    
    @Column
    private String language = "ar";
    
    @Column
    private String avatarColor = "#8AB4F8";
    
    @Column
    private String cognitiveLevel = "beginner";
    
    @Column
    private boolean hasAutism = false;
}