package com.example.digitalstep.dto;

import jakarta.validation.constraints.NotNull;

public record CreateSessionRequest(
        @NotNull(message = "scenarioId는 필수입니다.")
        Long scenarioId
) {
}
