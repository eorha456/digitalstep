package com.example.digitalstep.dto;

public record WeakestStepResponse(
        Integer stepOrder,
        long mistakeCount,
        long totalDwellTimeMs,
        String reason
) {
}
