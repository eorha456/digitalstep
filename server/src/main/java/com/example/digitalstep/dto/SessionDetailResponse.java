package com.example.digitalstep.dto;

import java.util.List;

public record SessionDetailResponse(
        SessionSummaryResponse session,
        List<AttemptLogResponse> attempts,
        WeakestStepResponse weakestStep
) {
}
