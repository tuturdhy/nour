package com.nour.controller;

import com.nour.dto.LoginRequest;
import com.nour.dto.SignupRequest;
import com.nour.dto.AuthResponse;
import com.nour.dto.UserDTO;
import com.nour.model.User;
import com.nour.repository.UserRepository;
import com.nour.config.JwtUtil;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.Optional;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin(origins = "*")
public class AuthController {

    @Autowired
    private UserRepository userRepository;
    
    @Autowired
    private JwtUtil jwtUtil;
    
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    // 📝 SIGNUP
    @PostMapping("/signup")
    public ResponseEntity<AuthResponse> signup(@RequestBody SignupRequest request) {
        
        if (userRepository.existsByName(request.getName())) {
            return ResponseEntity.badRequest()
                .body(new AuthResponse(false, "اسم المستخدم موجود مسبقاً", null, null));
        }
        
        User user = new User();
        user.setName(request.getName());
        user.setPassword(passwordEncoder.encode(request.getPassword()));
        user.setEmail(request.getEmail());
        user.setChildName(request.getChildName());
        user.setAge(request.getAge());
        user.setLanguage(request.getLanguage() != null ? request.getLanguage() : "ar");
        user.setAvatarColor(request.getAvatarColor() != null ? request.getAvatarColor() : "#8AB4F8");
        
        userRepository.save(user);
        String token = jwtUtil.generateToken(user.getName());
        
        return ResponseEntity.ok(new AuthResponse(
            true, "تم إنشاء الحساب بنجاح ✨", token, new UserDTO(user)
        ));
    }

    // 🔐 LOGIN
    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(@RequestBody LoginRequest request) {
        
        Optional<User> userOpt = userRepository.findByName(request.getName());
        
        if (userOpt.isEmpty()) {
            return ResponseEntity.badRequest()
                .body(new AuthResponse(false, "اسم المستخدم غير موجود", null, null));
        }
        
        User user = userOpt.get();
        
        if (!passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            return ResponseEntity.badRequest()
                .body(new AuthResponse(false, "كلمة المرور غير صحيحة", null, null));
        }
        
        String token = jwtUtil.generateToken(user.getName());
        
        return ResponseEntity.ok(new AuthResponse(
            true, "تم تسجيل الدخول بنجاح 🌟", token, new UserDTO(user)
        ));
    }
}