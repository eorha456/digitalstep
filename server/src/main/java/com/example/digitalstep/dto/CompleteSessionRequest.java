package com.example.digitalstep.dto;

import com.example.digitalstep.entity.SessionStatus;

public record CompleteSessionRequest(
        SessionStatus requestedStatus
) {
}
