package com.postgres.android_proyect.facade;

import com.postgres.android_proyect.models.Comentario;
import com.postgres.android_proyect.models.Reaccion;
import com.postgres.android_proyect.models.T1Post;
import com.postgres.android_proyect.repository.T1PostRepository;
import com.postgres.android_proyect.repository.ComentarioRepository;
import com.postgres.android_proyect.repository.ReaccionRepository;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Service
public class T1PostFacade {

    private final T1PostRepository postRepository;
    private final ComentarioRepository comentarioRepository;
    private final ReaccionRepository reaccionRepository;

    public T1PostFacade(T1PostRepository postRepository,
                       ComentarioRepository comentarioRepository,
                       ReaccionRepository reaccionRepository) {
        this.postRepository = postRepository;
        this.comentarioRepository = comentarioRepository;
        this.reaccionRepository = reaccionRepository;
    }

    public Comentario agregarComentario(Long postId, String texto) {
        T1Post post = postRepository.findById(postId)
                .orElseThrow(() -> new RuntimeException("Error: El Post de T1 con ID " + postId + " no existe en la DB."));
        Comentario comentario = new Comentario(texto, post);
        return comentarioRepository.save(comentario);
    }

    public List<Comentario> obtenerComentarios(Long postId) {
        return comentarioRepository.findByPostId(postId);
    }

    public Reaccion agregarReaccion(Long postId, String tipo) {
        T1Post post = postRepository.findById(postId)
                .orElseThrow(() -> new RuntimeException("Post de T1 no encontrado"));
        Reaccion reaccion = new Reaccion(tipo, post);
        return reaccionRepository.save(reaccion);
    }

    public List<Reaccion> obtenerReacciones(Long postId) {
        return reaccionRepository.findByPostId(postId);
    }

    public Map<String, Long> contarReacciones(Long postId) {
        List<Reaccion> reacciones = reaccionRepository.findByPostId(postId);
        Map<String, Long> conteo = new java.util.HashMap<>();
        for (Reaccion r : reacciones) {
            conteo.merge(r.getTipo(), 1L, Long::sum);
        }
        return conteo;
    }
}