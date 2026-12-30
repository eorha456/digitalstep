package com.example.digitalstep.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Entity
@Table(
        name = "kiosk_step",
        uniqueConstraints = {
                @UniqueConstraint(name = "uk_kiosk_step_scenario_order", columnNames = {"scenario_id", "step_order"})
        }
)
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class KioskStep {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "scenario_id", nullable = false)
    private KioskScenario scenario;

    @Column(name = "step_order", nullable = false)
    private Integer stepOrder;

    @Column(name = "instruction_text", nullable = false, length = 250)
    private String instructionText;

    @Column(name = "expected_target_key", nullable = false, length = 64)
    private String expectedTargetKey;

    @Column(name = "hint_text", nullable = false, length = 250)
    private String hintText;

    @Column(name = "hint_after_mistakes", nullable = false)
    private Integer hintAfterMistakes;

    @Column(name = "options_json", nullable = false, columnDefinition = "TEXT")
    private String optionsJson;

    @Builder
    public KioskStep(
            KioskScenario scenario,
            Integer stepOrder,
            String instructionText,
            String expectedTargetKey,
            String hintText,
            Integer hintAfterMistakes,
            String optionsJson
    ) {
        this.scenario = scenario;
        this.stepOrder = stepOrder;
        this.instructionText = instructionText;
        this.expectedTargetKey = expectedTargetKey;
        this.hintText = hintText;
        this.hintAfterMistakes = hintAfterMistakes;
        this.optionsJson = optionsJson;
    }
}
