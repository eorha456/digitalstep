package com.example.digitalstep.service;

import com.example.digitalstep.dto.ScenarioResponse;
import com.example.digitalstep.dto.StepResponse;
import com.example.digitalstep.entity.KioskScenario;
import com.example.digitalstep.entity.ScenarioStatus;
import com.example.digitalstep.exception.BusinessException;
import com.example.digitalstep.exception.ErrorCode;
import com.example.digitalstep.repository.KioskScenarioRepository;
import com.example.digitalstep.repository.KioskStepRepository;
import java.util.Comparator;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ScenarioService {

    private static final Comparator<KioskScenario> DISPLAY_ORDER_COMPARATOR =
            Comparator.comparing(KioskScenario::getDisplayOrder, Comparator.nullsLast(Integer::compareTo))
                    .thenComparing(KioskScenario::getId, Comparator.nullsLast(Long::compareTo));

    private final KioskScenarioRepository scenarioRepository;
    private final KioskStepRepository stepRepository;

    public List<ScenarioResponse> getActiveScenarios() {
        return scenarioRepository
                .findByScenarioStatusOrderByDisplayOrderAsc(ScenarioStatus.ACTIVE)
                .stream()
                .filter(scenario -> scenario.getScenarioStatus() == ScenarioStatus.ACTIVE)
                .sorted(DISPLAY_ORDER_COMPARATOR)
                .map(ScenarioResponse::from)
                .toList();
    }

    public List<StepResponse> getScenarioSteps(Long scenarioId) {
        if (!scenarioRepository.existsById(scenarioId)) {
            throw new BusinessException(ErrorCode.SCENARIO_NOT_FOUND);
        }
        return stepRepository
                .findByScenarioIdOrderByStepOrderAsc(scenarioId)
                .stream()
                .map(StepResponse::from)
                .toList();
    }
}
