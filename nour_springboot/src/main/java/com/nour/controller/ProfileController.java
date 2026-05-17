package com.nour.controller;

import com.nour.dto.ChildProfile;
import com.nour.model.User;
import com.nour.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/profile")
@CrossOrigin(origins = "*")
public class ProfileController {

    @Autowired
    private UserRepository userRepository;

    @GetMapping("/{name}")
    public ResponseEntity<ChildProfile> getProfile(@PathVariable String name) {
        var userOpt = userRepository.findByName(name);
        if (userOpt.isEmpty()) return ResponseEntity.notFound().build();
        
        User u = userOpt.get();
        return ResponseEntity.ok(new ChildProfile(
            u.getId(),
            u.getChildName() != null ? u.getChildName() : u.getName(),
            u.getAge(),  // ✅ Integer, peut être null
            u.getLanguage() != null ? u.getLanguage() : "ar",
            null, null,
            u.isHasAutism(),  // ✅ boolean primitif dans User → OK
            null, null, null,
            u.getAvatarColor() != null ? u.getAvatarColor() : "#8AB4F8"
        ));
    }

    @PutMapping("/{name}")
    public ResponseEntity<ChildProfile> updateProfile(
            @PathVariable String name,
            @RequestBody ChildProfile updates) {
        
        var userOpt = userRepository.findByName(name);
        if (userOpt.isEmpty()) return ResponseEntity.notFound().build();
        
        User u = userOpt.get();
        if (updates.getAge() != null) u.setAge(updates.getAge());  // ✅ Integer != null OK
        if (updates.getLanguage() != null) u.setLanguage(updates.getLanguage());
        if (updates.getAvatarColor() != null) u.setAvatarColor(updates.getAvatarColor());
        if (updates.getCognitiveLevel() != null) u.setCognitiveLevel(updates.getCognitiveLevel());
        if (updates.getHasAutism() != null && updates.getHasAutism()) u.setHasAutism(true);  // ✅ Boolean != null
        
        userRepository.save(u);
        return ResponseEntity.ok(updates);
    }
}
