package com.example.digitalstep.dto;

import com.example.digitalstep.entity.KioskStep;

public record StepResponse(
        Long id,
        Integer stepOrder,
        String instructionText,
        String expectedTargetKey,
        String hintText,
        Integer hintAfterMistakes,
        String optionsJson
) {
    public static StepResponse from(KioskStep step) {
        return new StepResponse(
                step.getId(),
                step.getStepOrder(),
                step.getInstructionText(),
                step.getExpectedTargetKey(),
                step.getHintText(),
                step.getHintAfterMistakes(),
                step.getOptionsJson()
        );
    }
}
