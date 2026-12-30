package com.example.digitalstep.service;

import com.example.digitalstep.dto.AttemptLogResponse;
import com.example.digitalstep.dto.AttemptResponse;
import com.example.digitalstep.dto.CompleteSessionRequest;
import com.example.digitalstep.dto.CompleteSessionResponse;
import com.example.digitalstep.dto.CreateSessionRequest;
import com.example.digitalstep.dto.PagedSessionResponse;
import com.example.digitalstep.dto.RecordAttemptRequest;
import com.example.digitalstep.dto.SessionDetailResponse;
import com.example.digitalstep.dto.SessionSummaryResponse;
import com.example.digitalstep.dto.WeakestStepResponse;
import com.example.digitalstep.entity.KioskScenario;
import com.example.digitalstep.entity.KioskStep;
import com.example.digitalstep.entity.PracticeSession;
import com.example.digitalstep.entity.ResultGrade;
import com.example.digitalstep.entity.SessionStatus;
import com.example.digitalstep.entity.StepAttemptLog;
import com.example.digitalstep.exception.BusinessException;
import com.example.digitalstep.exception.ErrorCode;
import com.example.digitalstep.repository.KioskScenarioRepository;
import com.example.digitalstep.repository.KioskStepRepository;
import com.example.digitalstep.repository.PracticeSessionRepository;
import com.example.digitalstep.repository.StepAttemptLogRepository;
import java.time.LocalDateTime;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class PracticeSessionService {

    private static final int DEFAULT_PAGE_SIZE = 10;
    private static final int MAX_PAGE_SIZE = 50;

    private final KioskScenarioRepository scenarioRepository;
    private final KioskStepRepository stepRepository;
    private final PracticeSessionRepository sessionRepository;
    private final StepAttemptLogRepository attemptLogRepository;

    @Transactional
    public SessionSummaryResponse createSession(CreateSessionRequest request) {
        KioskScenario scenario = scenarioRepository.findById(request.scenarioId())
                .orElseThrow(() -> new BusinessException(ErrorCode.SCENARIO_NOT_FOUND));

        PracticeSession session = sessionRepository.save(PracticeSession.builder()
                .scenario(scenario)
                .sessionStatus(SessionStatus.IN_PROGRESS)
                .currentStepOrder(1)
                .totalMistakeCount(0)
                .totalDurationMs(0L)
                .build());

        return SessionSummaryResponse.from(session);
    }

    @Transactional
    public AttemptResponse recordAttempt(Long sessionId, RecordAttemptRequest request) {
        PracticeSession session = findSessionOrThrow(sessionId);
        if (session.isClosed()) {
            throw new BusinessException(ErrorCode.SESSION_ALREADY_CLOSED);
        }

        KioskStep step = stepRepository
                .findByScenarioIdAndStepOrder(session.getScenario().getId(), request.stepOrder())
                .orElseThrow(() -> new BusinessException(ErrorCode.STEP_NOT_FOUND));

        boolean isCorrect = step.getExpectedTargetKey().equals(request.tappedTargetKey());
        int totalSteps = (int) stepRepository.countByScenarioId(session.getScenario().getId());

        attemptLogRepository.save(StepAttemptLog.builder()
                .session(session)
                .stepOrder(request.stepOrder())
                .tappedTargetKey(request.tappedTargetKey())
                .isCorrect(isCorrect)
                .dwellTimeMs(request.dwellTimeMs())
                .build());

        session.recordAttempt(isCorrect, request.dwellTimeMs(), totalSteps);

        long mistakeCountForStep = attemptLogRepository
                .countBySessionIdAndStepOrderAndIsCorrectFalse(sessionId, request.stepOrder());
        boolean showHint = !isCorrect && mistakeCountForStep >= step.getHintAfterMistakes();

        String feedbackMessage;
        if (isCorrect) {
            feedbackMessage = "잘하셨습니다! 다음 단계로 넘어갑니다.";
        } else if (showHint) {
            feedbackMessage = step.getHintText();
        } else {
            feedbackMessage = "조금 다른 버튼을 눌렀어요. 천천히 다시 볼까요?";
        }

        return new AttemptResponse(
                session.getId(),
                request.stepOrder(),
                isCorrect,
                mistakeCountForStep,
                showHint,
                showHint ? step.getHintText() : null,
                feedbackMessage,
                session.getCurrentStepOrder(),
                session.getTotalMistakeCount(),
                session.getTotalDurationMs()
        );
    }

    @Transactional
    public CompleteSessionResponse completeSession(Long sessionId, CompleteSessionRequest request) {
        PracticeSession session = findSessionOrThrow(sessionId);
        if (session.isClosed()) {
            throw new BusinessException(ErrorCode.SESSION_ALREADY_CLOSED);
        }

        KioskScenario scenario = session.getScenario();
        long limitMs = scenario.getTimeLimitSeconds() * 1000L;
        SessionStatus requested = request == null ? null : request.requestedStatus();

        SessionStatus finalStatus;
        if (requested == SessionStatus.ABORTED) {
            finalStatus = SessionStatus.ABORTED;
        } else if (requested == SessionStatus.TIMEOUT || session.getTotalDurationMs() > limitMs) {
            finalStatus = SessionStatus.TIMEOUT;
        } else {
            finalStatus = SessionStatus.COMPLETED;
        }

        ResultGrade grade;
        if (finalStatus == SessionStatus.COMPLETED
                && session.getTotalMistakeCount() <= scenario.getMaxMistakesForPass()) {
            grade = ResultGrade.PASSED;
        } else {
            grade = ResultGrade.RETRY_RECOMMENDED;
        }

        LocalDateTime completedAt = LocalDateTime.now();
        session.complete(finalStatus, grade, completedAt);

        List<StepAttemptLog> logs = attemptLogRepository.findBySessionIdOrderByAttemptedAtAsc(sessionId);
        WeakestStepResponse weakestStep = findWeakestStep(logs);

        String message = buildResultMessage(finalStatus, grade, session.getTotalMistakeCount());
        return new CompleteSessionResponse(
                session.getId(),
                finalStatus,
                grade,
                session.getTotalMistakeCount(),
                session.getTotalDurationMs(),
                completedAt,
                weakestStep,
                message
        );
    }

    public PagedSessionResponse getSessions(int page, int size) {
        int safePage = Math.max(page, 0);
        int safeSize = size <= 0 ? DEFAULT_PAGE_SIZE : Math.min(size, MAX_PAGE_SIZE);

        Page<PracticeSession> result = sessionRepository
                .findAllByOrderByStartedAtDesc(PageRequest.of(safePage, safeSize));

        List<SessionSummaryResponse> items = result.getContent().stream()
                .map(SessionSummaryResponse::from)
                .toList();

        return new PagedSessionResponse(
                items,
                result.getNumber(),
                result.getSize(),
                result.getTotalElements(),
                result.getTotalPages()
        );
    }

    public SessionDetailResponse getSessionDetail(Long sessionId) {
        PracticeSession session = findSessionOrThrow(sessionId);
        List<StepAttemptLog> logs = attemptLogRepository.findBySessionIdOrderByAttemptedAtAsc(sessionId);
        List<AttemptLogResponse> attemptResponses = logs.stream()
                .map(AttemptLogResponse::from)
                .toList();
        WeakestStepResponse weakestStep = findWeakestStep(logs);

        return new SessionDetailResponse(
                SessionSummaryResponse.from(session),
                attemptResponses,
                weakestStep
        );
    }

    private PracticeSession findSessionOrThrow(Long sessionId) {
        return sessionRepository.findById(sessionId)
                .orElseThrow(() -> new BusinessException(ErrorCode.SESSION_NOT_FOUND));
    }

    private WeakestStepResponse findWeakestStep(List<StepAttemptLog> logs) {
        if (logs.isEmpty()) {
            return null;
        }
        Map<Integer, List<StepAttemptLog>> byStep = logs.stream()
                .collect(Collectors.groupingBy(StepAttemptLog::getStepOrder));

        return byStep.entrySet().stream()
                .map(entry -> {
                    int stepOrder = entry.getKey();
                    long mistakes = entry.getValue().stream()
                            .filter(log -> Boolean.FALSE.equals(log.getIsCorrect()))
                            .count();
                    long dwell = entry.getValue().stream()
                            .mapToLong(StepAttemptLog::getDwellTimeMs)
                            .sum();
                    String reason = mistakes > 0
                            ? stepOrder + "단계에서 " + mistakes + "회 실수했습니다."
                            : stepOrder + "단계에서 가장 오래 머물렀습니다.";
                    return new WeakestStepResponse(stepOrder, mistakes, dwell, reason);
                })
                .max(Comparator.comparingLong(WeakestStepResponse::mistakeCount)
                        .thenComparingLong(WeakestStepResponse::totalDwellTimeMs))
                .orElse(null);
    }

    private String buildResultMessage(SessionStatus status, ResultGrade grade, int totalMistakes) {
        if (status == SessionStatus.TIMEOUT) {
            return "제한 시간 300초를 초과했습니다. 천천히 다시 도전해 보세요.";
        }
        if (status == SessionStatus.ABORTED) {
            return "연습을 중간에 종료했습니다. 언제든 다시 시작할 수 있습니다.";
        }
        if (grade == ResultGrade.PASSED) {
            return "참 잘하셨습니다! 총 오터치 " + totalMistakes + "회로 연습을 통과했습니다.";
        }
        return "끝까지 완료하셨어요! 오터치가 " + totalMistakes + "회였으니 한 번 더 연습해 보세요.";
    }
}
