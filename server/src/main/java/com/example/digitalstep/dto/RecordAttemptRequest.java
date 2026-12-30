package com.example.digitalstep.dto;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record RecordAttemptRequest(
        @NotNull(message = "stepOrder는 필수입니다.")
        @Min(value = 1, message = "stepOrder는 1 이상이어야 합니다.")
        Integer stepOrder,

        @NotBlank(message = "tappedTargetKey는 필수입니다.")
        String tappedTargetKey,

        @NotNull(message = "dwellTimeMs는 필수입니다.")
        @Min(value = 0, message = "dwellTimeMs는 0 이상이어야 합니다.")
        Long dwellTimeMs
) {
}
