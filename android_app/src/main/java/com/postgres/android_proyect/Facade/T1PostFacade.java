package com.postgres.android_proyect.Facade;

import com.postgres.android_proyect.models.*;
import com.postgres.android_proyect.repository.*;
import org.springframework.stereotype.Service;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class T1PostFacade {

    private final T1PostRepository t1PostRepository;
    private final UserRepository userRepository;
    private final ComentarioRepository comentarioRepository;
    private final ReaccionRepository reaccionRepository;

    public T1PostFacade(T1PostRepository t1PostRepository, UserRepository userRepository, 
                        ComentarioRepository comentarioRepository, ReaccionRepository reaccionRepository) {
        this.t1PostRepository = t1PostRepository;
        this.userRepository = userRepository;
        this.comentarioRepository = comentarioRepository;
        this.reaccionRepository = reaccionRepository;
    }

    // MÉTODOS DE POSTS
    public List<T1Post> obtenerPostsPorUsuario(Long userId) {
        return t1PostRepository.findByUserId(userId);
    }

    public T1Post crearPost(Long userId, CreateT1PostRequest request) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("Usuario no encontrado"));
        T1Post post = new T1Post(request.getNombre(), request.getFecha(), 
                                 request.getDescripcion(), request.getCaracteristicas(), 
                                 request.getUrlPhoto());
        post.setUser(user);
        return t1PostRepository.save(post);
    }

    public boolean eliminarPost(Long id) {
        if (t1PostRepository.existsById(id)) {
            t1PostRepository.deleteById(id);
            return true;
        }
        return false;
    }

    // MÉTODOS DE COMENTARIOS
    public Comentario agregarComentario(Long postId, String texto) {
        T1Post post = t1PostRepository.findById(postId)
                .orElseThrow(() -> new RuntimeException("Post no encontrado"));
        Comentario c = new Comentario();
        c.setTexto(texto);
        c.setPost(post);
        return comentarioRepository.save(c);
    }

    public List<Comentario> obtenerComentarios(Long postId) {
        return comentarioRepository.findByPostId(postId);
    }

    // MÉTODOS DE REACCIONES
    public Reaccion agregarReaccion(Long postId, String tipo) {
        T1Post post = t1PostRepository.findById(postId)
                .orElseThrow(() -> new RuntimeException("Post no encontrado"));
        Reaccion r = new Reaccion();
        r.setTipo(tipo);
        r.setPost(post);
        return reaccionRepository.save(r);
    }

    public List<Reaccion> obtenerReacciones(Long postId) {
        return reaccionRepository.findByPostId(postId);
    }

    public Map<String, Long> contarReacciones(Long postId) {
        List<Reaccion> reacciones = reaccionRepository.findByPostId(postId);
        return reacciones.stream()
                .collect(Collectors.groupingBy(Reaccion::getTipo, Collectors.counting()));
    }
}