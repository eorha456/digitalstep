package com.example.digitalstep.dto;

import com.example.digitalstep.entity.StepAttemptLog;
import java.time.LocalDateTime;

public record AttemptLogResponse(
        Long id,
        Integer stepOrder,
        String tappedTargetKey,
        Boolean isCorrect,
        Long dwellTimeMs,
        LocalDateTime attemptedAt
) {
    public static AttemptLogResponse from(StepAttemptLog log) {
        return new AttemptLogResponse(
                log.getId(),
                log.getStepOrder(),
                log.getTappedTargetKey(),
                log.getIsCorrect(),
                log.getDwellTimeMs(),
                log.getAttemptedAt()
        );
    }
}
