package com.example.digitalstep.dto;

import com.example.digitalstep.entity.KioskScenario;

public record ScenarioResponse(
        Long id,
        String title,
        String description,
        Integer displayOrder,
        Integer timeLimitSeconds,
        Integer maxMistakesForPass
) {
    public static ScenarioResponse from(KioskScenario scenario) {
        return new ScenarioResponse(
                scenario.getId(),
                scenario.getTitle(),
                scenario.getDescription(),
                scenario.getDisplayOrder(),
                scenario.getTimeLimitSeconds(),
                scenario.getMaxMistakesForPass()
        );
    }
}
