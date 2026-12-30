package com.example.digitalstep.repository;

import com.example.digitalstep.entity.StepAttemptLog;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface StepAttemptLogRepository extends JpaRepository<StepAttemptLog, Long> {

    List<StepAttemptLog> findBySessionIdOrderByAttemptedAtAsc(Long sessionId);

    long countBySessionIdAndStepOrderAndIsCorrectFalse(Long sessionId, Integer stepOrder);
}
