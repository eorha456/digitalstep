package com.example.digitalstep.dto;

import com.example.digitalstep.entity.ResultGrade;
import com.example.digitalstep.entity.SessionStatus;
import java.time.LocalDateTime;

public record CompleteSessionResponse(
        Long sessionId,
        SessionStatus sessionStatus,
        ResultGrade resultGrade,
        Integer totalMistakeCount,
        Long totalDurationMs,
        LocalDateTime completedAt,
        WeakestStepResponse weakestStep,
        String message
) {
}
