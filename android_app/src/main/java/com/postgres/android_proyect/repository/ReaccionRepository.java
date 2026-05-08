package com.postgres.android_proyect.repository;

import com.postgres.android_proyect.models.Reaccion;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface ReaccionRepository extends JpaRepository<Reaccion, Long> {
    // Aquí también cambiamos a PostId
    List<Reaccion> findByPostId(Long postId);
    long countByPostId(Long postId);
}