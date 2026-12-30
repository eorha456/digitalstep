package com.example.digitalstep.repository;

import com.example.digitalstep.entity.PracticeSession;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PracticeSessionRepository extends JpaRepository<PracticeSession, Long> {

    Page<PracticeSession> findAllByOrderByStartedAtDesc(Pageable pageable);
}
