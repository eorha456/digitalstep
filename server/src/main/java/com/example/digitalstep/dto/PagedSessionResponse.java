package com.example.digitalstep.dto;

import java.util.List;

public record PagedSessionResponse(
        List<SessionSummaryResponse> items,
        int page,
        int size,
        long totalElements,
        int totalPages
) {
}
