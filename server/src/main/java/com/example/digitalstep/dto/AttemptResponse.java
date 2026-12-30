package com.example.digitalstep.dto;

public record AttemptResponse(
        Long sessionId,
        Integer stepOrder,
        boolean isCorrect,
        long mistakeCountForStep,
        boolean showHint,
        String hintText,
        String feedbackMessage,
        Integer nextStepOrder,
        Integer totalMistakeCount,
        Long totalDurationMs
) {
}
