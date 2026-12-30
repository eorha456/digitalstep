package com.example.digitalstep.controller;

import com.example.digitalstep.dto.AttemptResponse;
import com.example.digitalstep.dto.CompleteSessionRequest;
import com.example.digitalstep.dto.CompleteSessionResponse;
import com.example.digitalstep.dto.CreateSessionRequest;
import com.example.digitalstep.dto.PagedSessionResponse;
import com.example.digitalstep.dto.RecordAttemptRequest;
import com.example.digitalstep.dto.SessionDetailResponse;
import com.example.digitalstep.dto.SessionSummaryResponse;
import com.example.digitalstep.service.PracticeSessionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/sessions")
@RequiredArgsConstructor
public class PracticeSessionController {

    private final PracticeSessionService sessionService;

    @PostMapping
    public ResponseEntity<SessionSummaryResponse> createSession(
            @Valid @RequestBody CreateSessionRequest request
    ) {
        SessionSummaryResponse response = sessionService.createSession(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @PostMapping("/{sessionId}/attempts")
    public ResponseEntity<AttemptResponse> recordAttempt(
            @PathVariable("sessionId") Long sessionId,
            @Valid @RequestBody RecordAttemptRequest request
    ) {
        AttemptResponse response = sessionService.recordAttempt(sessionId, request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @PostMapping("/{sessionId}/complete")
    public CompleteSessionResponse completeSession(
            @PathVariable("sessionId") Long sessionId,
            @RequestBody(required = false) CompleteSessionRequest request
    ) {
        return sessionService.completeSession(sessionId, request);
    }

    @GetMapping
    public PagedSessionResponse getSessions(
            @RequestParam(name = "page", defaultValue = "0") int page,
            @RequestParam(name = "size", defaultValue = "10") int size
    ) {
        return sessionService.getSessions(page, size);
    }

    @GetMapping("/{sessionId}")
    public SessionDetailResponse getSessionDetail(@PathVariable("sessionId") Long sessionId) {
        return sessionService.getSessionDetail(sessionId);
    }
}
