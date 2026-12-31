package com.example.digitalstep;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.example.digitalstep.entity.KioskScenario;
import com.example.digitalstep.entity.ScenarioStatus;
import com.example.digitalstep.repository.KioskScenarioRepository;
import com.example.digitalstep.repository.KioskStepRepository;
import com.example.digitalstep.repository.PracticeSessionRepository;
import com.example.digitalstep.repository.StepAttemptLogRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;

@SpringBootTest
@Transactional
class ScenarioReq001Tests {

    @Autowired
    private WebApplicationContext context;

    @Autowired
    private KioskScenarioRepository scenarioRepository;

    @Autowired
    private KioskStepRepository stepRepository;

    @Autowired
    private PracticeSessionRepository sessionRepository;

    @Autowired
    private StepAttemptLogRepository attemptLogRepository;

    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        this.mockMvc = MockMvcBuilders.webAppContextSetup(context).build();
    }

    @Test
    void tc001_returnsOnlyActiveScenariosOrderedByDisplayOrderAsc() throws Exception {
        attemptLogRepository.deleteAll();
        sessionRepository.deleteAll();
        stepRepository.deleteAll();
        scenarioRepository.deleteAll();

        scenarioRepository.save(KioskScenario.builder()
                .title("카페 주문 연습")
                .description("매장 이용부터 모의 결제까지 연습합니다.")
                .scenarioStatus(ScenarioStatus.ACTIVE)
                .displayOrder(1)
                .timeLimitSeconds(300)
                .maxMistakesForPass(3)
                .build());
        scenarioRepository.save(KioskScenario.builder()
                .title("영화관 예매 연습")
                .description("상영 시간 선택부터 좌석 선택, 결제까지 연습합니다.")
                .scenarioStatus(ScenarioStatus.ACTIVE)
                .displayOrder(3)
                .timeLimitSeconds(300)
                .maxMistakesForPass(3)
                .build());
        scenarioRepository.save(KioskScenario.builder()
                .title("비활성 시나리오")
                .description("목록에 노출되면 안 되는 비활성 연습입니다.")
                .scenarioStatus(ScenarioStatus.INACTIVE)
                .displayOrder(0)
                .timeLimitSeconds(300)
                .maxMistakesForPass(3)
                .build());
        scenarioRepository.save(KioskScenario.builder()
                .title("패스트푸드 주문 연습")
                .description("버거 세트 선택과 결제 과정을 연습합니다.")
                .scenarioStatus(ScenarioStatus.ACTIVE)
                .displayOrder(2)
                .timeLimitSeconds(240)
                .maxMistakesForPass(3)
                .build());

        mockMvc.perform(get("/api/scenarios"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(3))
                .andExpect(jsonPath("$[0].displayOrder").value(1))
                .andExpect(jsonPath("$[0].title").value("카페 주문 연습"))
                .andExpect(jsonPath("$[0].timeLimitSeconds").value(300))
                .andExpect(jsonPath("$[0].maxMistakesForPass").value(3))
                .andExpect(jsonPath("$[1].displayOrder").value(2))
                .andExpect(jsonPath("$[1].title").value("패스트푸드 주문 연습"))
                .andExpect(jsonPath("$[2].displayOrder").value(3))
                .andExpect(jsonPath("$[2].title").value("영화관 예매 연습"));
    }

    @Test
    void tc001_returnsEmptyListWith200WhenNoActiveScenariosExist() throws Exception {
        attemptLogRepository.deleteAll();
        sessionRepository.deleteAll();
        stepRepository.deleteAll();
        scenarioRepository.deleteAll();

        scenarioRepository.save(KioskScenario.builder()
                .title("점검 중인 연습")
                .description("현재 비활성 상태입니다.")
                .scenarioStatus(ScenarioStatus.INACTIVE)
                .displayOrder(1)
                .timeLimitSeconds(300)
                .maxMistakesForPass(3)
                .build());

        mockMvc.perform(get("/api/scenarios"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(0));
    }
}
