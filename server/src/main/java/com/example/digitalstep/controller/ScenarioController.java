package com.example.digitalstep.controller;

import com.example.digitalstep.dto.ScenarioResponse;
import com.example.digitalstep.dto.StepResponse;
import com.example.digitalstep.service.ScenarioService;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/scenarios")
@RequiredArgsConstructor
public class ScenarioController {

    private final ScenarioService scenarioService;

    @GetMapping
    public ResponseEntity<List<ScenarioResponse>> getActiveScenarios() {
        return ResponseEntity.ok(scenarioService.getActiveScenarios());
    }

    @GetMapping("/{id}/steps")
    public List<StepResponse> getScenarioSteps(@PathVariable("id") Long scenarioId) {
        return scenarioService.getScenarioSteps(scenarioId);
    }
}
