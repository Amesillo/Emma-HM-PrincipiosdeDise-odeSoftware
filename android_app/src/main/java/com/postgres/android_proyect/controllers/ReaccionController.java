package com.postgres.android_proyect.controllers;

// CORRECCIÓN: La 'F' de Facade debe ser mayúscula y terminar en .T1PostFacade
import com.postgres.android_proyect.Facade.T1PostFacade;
import com.postgres.android_proyect.models.Reaccion;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@CrossOrigin(origins = "*")
@RestController
@RequestMapping("/api/t1-posts")
public class ReaccionController {

    private final T1PostFacade t1PostFacade;

    // Inyección por constructor (esta parte está perfecta)
    public ReaccionController(T1PostFacade t1PostFacade) {
        this.t1PostFacade = t1PostFacade;
    }

    @PostMapping("/{id}/reacciones")
    public ResponseEntity<?> reaccionar(@PathVariable Long id, @RequestBody Map<String, String> body) {
        try {
            Reaccion r = t1PostFacade.agregarReaccion(id, body.get("tipo"));
            return ResponseEntity.ok(r);
        } catch (RuntimeException e) {
            return ResponseEntity.status(404).body(Map.of("error", e.getMessage()));
        }
    }

    @GetMapping("/{id}/reacciones")
    public ResponseEntity<List<Reaccion>> listar(@PathVariable Long id) {
        return ResponseEntity.ok(t1PostFacade.obtenerReacciones(id));
    }

    @GetMapping("/{id}/reacciones/conteo")
    public ResponseEntity<Map<String, Long>> conteo(@PathVariable Long id) {
        return ResponseEntity.ok(t1PostFacade.contarReacciones(id));
    }
}