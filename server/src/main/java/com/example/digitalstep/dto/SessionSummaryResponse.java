package com.example.digitalstep.dto;

import com.example.digitalstep.entity.PracticeSession;
import com.example.digitalstep.entity.ResultGrade;
import com.example.digitalstep.entity.SessionStatus;
import java.time.LocalDateTime;

public record SessionSummaryResponse(
        Long sessionId,
        Long scenarioId,
        String scenarioTitle,
        SessionStatus sessionStatus,
        ResultGrade resultGrade,
        Integer currentStepOrder,
        Integer totalMistakeCount,
        Long totalDurationMs,
        LocalDateTime startedAt,
        LocalDateTime completedAt
) {
    public static SessionSummaryResponse from(PracticeSession session) {
        return new SessionSummaryResponse(
                session.getId(),
                session.getScenario().getId(),
                session.getScenario().getTitle(),
                session.getSessionStatus(),
                session.getResultGrade(),
                session.getCurrentStepOrder(),
                session.getTotalMistakeCount(),
                session.getTotalDurationMs(),
                session.getStartedAt(),
                session.getCompletedAt()
        );
    }
}
