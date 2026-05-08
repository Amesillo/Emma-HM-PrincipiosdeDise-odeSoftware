package com.postgres.android_proyect.controllers;

import com.postgres.android_proyect.facade.T1PostFacade;
import com.postgres.android_proyect.models.Comentario;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@CrossOrigin(origins = "*")
@RestController
@RequestMapping("/api/t1-posts")
public class ComentarioController {

    private final T1PostFacade t1PostFacade;

    public ComentarioController(T1PostFacade t1PostFacade) {
        this.t1PostFacade = t1PostFacade;
    }

    @PostMapping("/{id}/comentarios")
    public ResponseEntity<?> agregar(@PathVariable Long id, @RequestBody Map<String, String> body) {
        try {
            Comentario c = t1PostFacade.agregarComentario(id, body.get("texto"));
            return ResponseEntity.ok(c);
        } catch (RuntimeException e) {
            return ResponseEntity.status(404).body(Map.of("error", e.getMessage()));
        }
    }

    @GetMapping("/{id}/comentarios")
    public ResponseEntity<List<Comentario>> listar(@PathVariable Long id) {
        return ResponseEntity.ok(t1PostFacade.obtenerComentarios(id));
    }
}