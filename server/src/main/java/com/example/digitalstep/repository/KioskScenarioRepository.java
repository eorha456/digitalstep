package com.example.digitalstep.repository;

import com.example.digitalstep.entity.KioskScenario;
import com.example.digitalstep.entity.ScenarioStatus;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface KioskScenarioRepository extends JpaRepository<KioskScenario, Long> {

    List<KioskScenario> findByScenarioStatusOrderByDisplayOrderAsc(ScenarioStatus scenarioStatus);
}
