package com.example.digitalstep.repository;

import com.example.digitalstep.entity.KioskStep;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface KioskStepRepository extends JpaRepository<KioskStep, Long> {

    List<KioskStep> findByScenarioIdOrderByStepOrderAsc(Long scenarioId);

    Optional<KioskStep> findByScenarioIdAndStepOrder(Long scenarioId, Integer stepOrder);

    long countByScenarioId(Long scenarioId);
}
