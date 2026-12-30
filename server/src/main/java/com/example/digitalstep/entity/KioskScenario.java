package com.example.digitalstep.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.LocalDateTime;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Entity
@Table(name = "kiosk_scenario")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class KioskScenario {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "title", nullable = false, length = 100)
    private String title;

    @Column(name = "description", nullable = false, length = 300)
    private String description;

    @Enumerated(EnumType.STRING)
    @Column(name = "scenario_status", nullable = false, length = 20)
    private ScenarioStatus scenarioStatus;

    @Column(name = "display_order", nullable = false)
    private Integer displayOrder;

    @Column(name = "time_limit_seconds", nullable = false)
    private Integer timeLimitSeconds;

    @Column(name = "max_mistakes_for_pass", nullable = false)
    private Integer maxMistakesForPass;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Builder
    public KioskScenario(
            String title,
            String description,
            ScenarioStatus scenarioStatus,
            Integer displayOrder,
            Integer timeLimitSeconds,
            Integer maxMistakesForPass
    ) {
        this.title = title;
        this.description = description;
        this.scenarioStatus = scenarioStatus;
        this.displayOrder = displayOrder;
        this.timeLimitSeconds = timeLimitSeconds;
        this.maxMistakesForPass = maxMistakesForPass;
    }

    @PrePersist
    void onCreate() {
        if (this.createdAt == null) {
            this.createdAt = LocalDateTime.now();
        }
    }
}
