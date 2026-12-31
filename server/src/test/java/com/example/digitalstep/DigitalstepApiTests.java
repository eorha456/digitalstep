package com.example.digitalstep;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.options;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.example.digitalstep.entity.KioskScenario;
import com.example.digitalstep.entity.ScenarioStatus;
import com.example.digitalstep.repository.KioskScenarioRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;

@SpringBootTest
@Transactional
class DigitalstepApiTests {

    @Autowired
    private WebApplicationContext context;

    @Autowired
    private KioskScenarioRepository scenarioRepository;

    private MockMvc mockMvc;
    private Long cafeScenarioId;

    @BeforeEach
    void setUp() {
        this.mockMvc = MockMvcBuilders.webAppContextSetup(context).build();
        KioskScenario cafe = scenarioRepository
                .findByScenarioStatusOrderByDisplayOrderAsc(ScenarioStatus.ACTIVE)
                .get(0);
        this.cafeScenarioId = cafe.getId();
    }

    @Test
    void tc001AndTc002_scenariosAndStepsAndMissingId404() throws Exception {
        mockMvc.perform(get("/api/scenarios"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(3))
                .andExpect(jsonPath("$[0].title").value("카페 주문 연습"))
                .andExpect(jsonPath("$[1].title").value("병원 접수 연습"))
                .andExpect(jsonPath("$[2].title").value("패스트푸드 주문 연습"))
                .andExpect(jsonPath("$[0].timeLimitSeconds").value(300));

        mockMvc.perform(get("/api/scenarios/{id}/steps", cafeScenarioId))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(5))
                .andExpect(jsonPath("$[0].stepOrder").value(1));

        mockMvc.perform(get("/api/scenarios/{id}/steps", 99999L))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.code").value("SCENARIO_NOT_FOUND"));
    }

    @Test
    void tc003ToTc005_attemptHintCompleteWeakestStepAndConflict409() throws Exception {
        MvcResult createResult = mockMvc.perform(post("/api/sessions")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"scenarioId\":" + cafeScenarioId + "}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.sessionStatus").value("IN_PROGRESS"))
                .andReturn();

        String body = createResult.getResponse().getContentAsString();
        Long sessionId = extractLongField(body, "sessionId");

        // dwellTimeMs 음수 -> 400
        mockMvc.perform(post("/api/sessions/{sessionId}/attempts", sessionId)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"stepOrder\":1,\"tappedTargetKey\":\"takeout\",\"dwellTimeMs\":-10}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("INVALID_REQUEST"));

        // 1회 오터치 -> showHint=false
        mockMvc.perform(post("/api/sessions/{sessionId}/attempts", sessionId)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"stepOrder\":1,\"tappedTargetKey\":\"takeout\",\"dwellTimeMs\":1000}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.isCorrect").value(false))
                .andExpect(jsonPath("$.mistakeCountForStep").value(1))
                .andExpect(jsonPath("$.showHint").value(false));

        // 2회 오터치 -> showHint=true
        mockMvc.perform(post("/api/sessions/{sessionId}/attempts", sessionId)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"stepOrder\":1,\"tappedTargetKey\":\"takeout\",\"dwellTimeMs\":1200}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.isCorrect").value(false))
                .andExpect(jsonPath("$.mistakeCountForStep").value(2))
                .andExpect(jsonPath("$.showHint").value(true));

        // 1단계 정답 -> nextStepOrder=2
        mockMvc.perform(post("/api/sessions/{sessionId}/attempts", sessionId)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"stepOrder\":1,\"tappedTargetKey\":\"dine_in\",\"dwellTimeMs\":800}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.isCorrect").value(true))
                .andExpect(jsonPath("$.nextStepOrder").value(2));

        // 종료 -> 오터치 2회(<=3)이므로 PASSED + weakestStep=1단계
        mockMvc.perform(post("/api/sessions/{sessionId}/complete", sessionId))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.sessionStatus").value("COMPLETED"))
                .andExpect(jsonPath("$.resultGrade").value("PASSED"))
                .andExpect(jsonPath("$.weakestStep.stepOrder").value(1))
                .andExpect(jsonPath("$.weakestStep.mistakeCount").value(2));

        // 이미 종료된 세션 재종료 -> 409
        mockMvc.perform(post("/api/sessions/{sessionId}/complete", sessionId))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("SESSION_ALREADY_CLOSED"));

        // 이력 목록 & 상세 & 없는 ID 404
        mockMvc.perform(get("/api/sessions").param("page", "0").param("size", "10"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.size").value(10))
                .andExpect(jsonPath("$.items[0].sessionId").value(sessionId));

        mockMvc.perform(get("/api/sessions/{sessionId}", sessionId))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.attempts.length()").value(3))
                .andExpect(jsonPath("$.weakestStep.stepOrder").value(1));

        mockMvc.perform(get("/api/sessions/{sessionId}", 99999L))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.code").value("SESSION_NOT_FOUND"));
    }

    @Test
    void localCorsPreflightAllowedForLocalhostOrigin() throws Exception {
        mockMvc.perform(options("/api/scenarios")
                        .header("Origin", "http://localhost:5173")
                        .header("Access-Control-Request-Method", "GET"))
                .andExpect(status().isOk())
                .andExpect(header().string("Access-Control-Allow-Origin", "http://localhost:5173"));
    }

    @Test
    void tc002_missingScenarioSessionReturns404AndTimeoutClosesAsRetryRecommended() throws Exception {
        // 없는 시나리오 ID로 세션 생성 -> 404
        mockMvc.perform(post("/api/sessions")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"scenarioId\":99999}"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.code").value("SCENARIO_NOT_FOUND"));

        // 정상 세션 생성 후 300초 초과 요청(TIMEOUT) -> TIMEOUT + RETRY_RECOMMENDED
        MvcResult createResult = mockMvc.perform(post("/api/sessions")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"scenarioId\":" + cafeScenarioId + "}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.sessionStatus").value("IN_PROGRESS"))
                .andReturn();

        Long sessionId = extractLongField(createResult.getResponse().getContentAsString(), "sessionId");

        mockMvc.perform(post("/api/sessions/{sessionId}/complete", sessionId)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"requestedStatus\":\"TIMEOUT\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.sessionStatus").value("TIMEOUT"))
                .andExpect(jsonPath("$.resultGrade").value("RETRY_RECOMMENDED"));
    }

    private Long extractLongField(String json, String fieldName) {
        String key = "\"" + fieldName + "\":";
        int start = json.indexOf(key) + key.length();
        int end = start;
        while (end < json.length() && Character.isDigit(json.charAt(end))) {
            end++;
        }
        return Long.parseLong(json.substring(start, end));
    }
}
