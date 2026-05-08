package com.postgres.android_proyect.controllers;

import java.util.List;
import java.util.Optional;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import com.postgres.android_proyect.models.T1Post;
import com.postgres.android_proyect.models.CreateT1PostRequest;
import com.postgres.android_proyect.models.User;
import com.postgres.android_proyect.repository.T1PostRepository;
import com.postgres.android_proyect.repository.UserRepository;

import jakarta.validation.Valid;

@CrossOrigin(origins = "*", maxAge = 3600)
@RestController
@RequestMapping("/api/t1-posts")
public class T1PostController {

    @Autowired
    private T1PostRepository t1PostRepository;

    @Autowired
    private UserRepository userRepository;

    @GetMapping
    public List<T1Post> getAll(@RequestParam Long userId) {
        return t1PostRepository.findByUserId(userId);
    }

    @PostMapping
    @Transactional
    public ResponseEntity<?> create(
            @RequestParam Long userId,
            @Valid @RequestBody CreateT1PostRequest request) {

        Optional<User> user = userRepository.findById(userId);
        if (user.isEmpty()) {
            return ResponseEntity.badRequest().body("Usuario no encontrado");
        }

        T1Post post = new T1Post(
            request.getNombre(),
            request.getFecha(),
            request.getDescripcion(),
            request.getCaracteristicas(),
            request.getUrlPhoto()
        );
        post.setUser(user.get());
        return ResponseEntity.ok(t1PostRepository.save(post));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        if (!t1PostRepository.existsById(id)) {
            return ResponseEntity.notFound().build();
        }
        t1PostRepository.deleteById(id);
        return ResponseEntity.noContent().build();
    }
}