package com.postgres.android_proyect.controllers;

import com.postgres.android_proyect.models.User;
import com.postgres.android_proyect.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.Map;
import java.util.Optional;

@CrossOrigin(origins = "*")
@RestController
@RequestMapping("/api/users")
public class UserController {

    @Autowired
    private UserRepository userRepository;

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody Map<String, String> body) {
        String correo = body.get("correo");
        String contrasena = body.get("contrasena");
        Optional<User> userOpt = userRepository.findByCorreo(correo);

        if (userOpt.isPresent() && userOpt.get().getContrasena().equals(contrasena)) {
            return ResponseEntity.ok(userOpt.get());
        }
        return ResponseEntity.status(401).body(Map.of("error", "Credenciales incorrectas"));
    }

    @PostMapping
    public ResponseEntity<User> registrar(@RequestBody User user) {
        return ResponseEntity.ok(userRepository.save(user));
    }
}