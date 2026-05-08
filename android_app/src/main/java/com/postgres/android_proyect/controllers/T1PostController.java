package com.postgres.android_proyect.controllers;

import com.postgres.android_proyect.Facade.T1PostFacade;
import com.postgres.android_proyect.models.T1Post;
import com.postgres.android_proyect.models.CreateT1PostRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import jakarta.validation.Valid;
import java.util.List;
import java.util.Map;

@CrossOrigin(origins = "*")
@RestController
@RequestMapping("/api/t1-posts")
public class T1PostController {

    private final T1PostFacade t1PostFacade;

    public T1PostController(T1PostFacade t1PostFacade) {
        this.t1PostFacade = t1PostFacade;
    }

    @GetMapping
    public ResponseEntity<List<T1Post>> getAll(@RequestParam Long userId) {
        return ResponseEntity.ok(t1PostFacade.obtenerPostsPorUsuario(userId));
    }

    @PostMapping
    public ResponseEntity<?> create(@RequestParam Long userId, @Valid @RequestBody CreateT1PostRequest request) {
        try {
            return ResponseEntity.ok(t1PostFacade.crearPost(userId, request));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        return t1PostFacade.eliminarPost(id) ? ResponseEntity.noContent().build() : ResponseEntity.notFound().build();
    }
}