package com.postgres.android_proyect.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import com.postgres.android_proyect.models.T1Post;
import java.util.List;

@Repository
public interface T1PostRepository extends JpaRepository<T1Post, Long> {
    List<T1Post> findByUserId(Long userId);
}