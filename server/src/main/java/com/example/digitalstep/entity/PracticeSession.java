package com.example.digitalstep.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.LocalDateTime;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Entity
@Table(name = "practice_session")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class PracticeSession {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "scenario_id", nullable = false)
    private KioskScenario scenario;

    @Enumerated(EnumType.STRING)
    @Column(name = "session_status", nullable = false, length = 20)
    private SessionStatus sessionStatus;

    @Enumerated(EnumType.STRING)
    @Column(name = "result_grade", length = 30)
    private ResultGrade resultGrade;

    @Column(name = "current_step_order", nullable = false)
    private Integer currentStepOrder;

    @Column(name = "total_mistake_count", nullable = false)
    private Integer totalMistakeCount;

    @Column(name = "total_duration_ms", nullable = false)
    private Long totalDurationMs;

    @Column(name = "started_at", nullable = false, updatable = false)
    private LocalDateTime startedAt;

    @Column(name = "completed_at")
    private LocalDateTime completedAt;

    @Builder
    public PracticeSession(
            KioskScenario scenario,
            SessionStatus sessionStatus,
            Integer currentStepOrder,
            Integer totalMistakeCount,
            Long totalDurationMs
    ) {
        this.scenario = scenario;
        this.sessionStatus = sessionStatus == null ? SessionStatus.IN_PROGRESS : sessionStatus;
        this.currentStepOrder = currentStepOrder == null ? 1 : currentStepOrder;
        this.totalMistakeCount = totalMistakeCount == null ? 0 : totalMistakeCount;
        this.totalDurationMs = totalDurationMs == null ? 0L : totalDurationMs;
    }

    @PrePersist
    void onCreate() {
        if (this.startedAt == null) {
            this.startedAt = LocalDateTime.now();
        }
    }

    public boolean isClosed() {
        return this.sessionStatus != SessionStatus.IN_PROGRESS;
    }

    public void recordAttempt(boolean isCorrect, long dwellTimeMs, int totalSteps) {
        this.totalDurationMs += dwellTimeMs;
        if (isCorrect) {
            if (this.currentStepOrder < totalSteps) {
                this.currentStepOrder += 1;
            }
        } else {
            this.totalMistakeCount += 1;
        }
    }

    public void complete(SessionStatus finalStatus, ResultGrade grade, LocalDateTime completedAt) {
        this.sessionStatus = finalStatus;
        this.resultGrade = grade;
        this.completedAt = completedAt;
    }
}
