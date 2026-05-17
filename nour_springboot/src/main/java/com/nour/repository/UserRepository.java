// src/main/java/com/nour/repository/UserRepository.java
package com.nour.repository;

import com.nour.model.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, String> {
    Optional<User> findByName(String name);  // 🔍 Login par NOM
    boolean existsByName(String name);       // ✅ Vérifier unicité
    Optional<User> findByEmail(String email);
}