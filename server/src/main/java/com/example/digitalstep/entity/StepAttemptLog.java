package com.example.digitalstep.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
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
@Table(name = "step_attempt_log")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class StepAttemptLog {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "session_id", nullable = false)
    private PracticeSession session;

    @Column(name = "step_order", nullable = false)
    private Integer stepOrder;

    @Column(name = "tapped_target_key", nullable = false, length = 64)
    private String tappedTargetKey;

    @Column(name = "is_correct", nullable = false)
    private Boolean isCorrect;

    @Column(name = "dwell_time_ms", nullable = false)
    private Long dwellTimeMs;

    @Column(name = "attempted_at", nullable = false, updatable = false)
    private LocalDateTime attemptedAt;

    @Builder
    public StepAttemptLog(
            PracticeSession session,
            Integer stepOrder,
            String tappedTargetKey,
            Boolean isCorrect,
            Long dwellTimeMs
    ) {
        this.session = session;
        this.stepOrder = stepOrder;
        this.tappedTargetKey = tappedTargetKey;
        this.isCorrect = isCorrect;
        this.dwellTimeMs = dwellTimeMs;
    }

    @PrePersist
    void onCreate() {
        if (this.attemptedAt == null) {
            this.attemptedAt = LocalDateTime.now();
        }
    }
}
