package com.example.digitalstep;

import static org.assertj.core.api.Assertions.assertThat;

import com.example.digitalstep.entity.KioskScenario;
import com.example.digitalstep.entity.KioskStep;
import com.example.digitalstep.entity.PracticeSession;
import com.example.digitalstep.entity.ScenarioStatus;
import com.example.digitalstep.entity.SessionStatus;
import com.example.digitalstep.entity.StepAttemptLog;
import com.example.digitalstep.repository.KioskScenarioRepository;
import com.example.digitalstep.repository.KioskStepRepository;
import com.example.digitalstep.repository.PracticeSessionRepository;
import com.example.digitalstep.repository.StepAttemptLogRepository;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.transaction.annotation.Transactional;

@SpringBootTest
@Transactional
class DigitalstepRepositoryTests {

    @Autowired
    private KioskScenarioRepository scenarioRepository;

    @Autowired
    private KioskStepRepository stepRepository;

    @Autowired
    private PracticeSessionRepository sessionRepository;

    @Autowired
    private StepAttemptLogRepository attemptLogRepository;

    @Test
    void seedDataLoadsCafeScenarioWithFiveSteps() {
        List<KioskScenario> activeScenarios =
                scenarioRepository.findByScenarioStatusOrderByDisplayOrderAsc(ScenarioStatus.ACTIVE);

        assertThat(activeScenarios).hasSize(3);
        assertThat(activeScenarios).extracting(KioskScenario::getTitle)
                .containsExactly("카페 주문 연습", "병원 접수 연습", "패스트푸드 주문 연습");

        KioskScenario cafe = activeScenarios.get(0);
        assertThat(cafe.getTitle()).isEqualTo("카페 주문 연습");
        assertThat(cafe.getTimeLimitSeconds()).isEqualTo(300);
        assertThat(cafe.getMaxMistakesForPass()).isEqualTo(3);

        List<KioskStep> steps = stepRepository.findByScenarioIdOrderByStepOrderAsc(cafe.getId());
        assertThat(steps).hasSize(5);
        assertThat(steps).extracting(KioskStep::getStepOrder).containsExactly(1, 2, 3, 4, 5);
        assertThat(steps.get(0).getExpectedTargetKey()).isEqualTo("dine_in");
        assertThat(steps.get(4).getExpectedTargetKey()).isEqualTo("mock_card_pay");
    }

    @Test
    void sessionAndAttemptLogsPersistAndCountMistakes() {
        KioskScenario cafe = scenarioRepository
                .findByScenarioStatusOrderByDisplayOrderAsc(ScenarioStatus.ACTIVE)
                .get(0);

        PracticeSession session = sessionRepository.save(PracticeSession.builder()
                .scenario(cafe)
                .sessionStatus(SessionStatus.IN_PROGRESS)
                .build());

        attemptLogRepository.save(StepAttemptLog.builder()
                .session(session)
                .stepOrder(1)
                .tappedTargetKey("takeout")
                .isCorrect(false)
                .dwellTimeMs(1500L)
                .build());
        attemptLogRepository.save(StepAttemptLog.builder()
                .session(session)
                .stepOrder(1)
                .tappedTargetKey("takeout")
                .isCorrect(false)
                .dwellTimeMs(1200L)
                .build());

        long mistakeCount = attemptLogRepository
                .countBySessionIdAndStepOrderAndIsCorrectFalse(session.getId(), 1);
        assertThat(mistakeCount).isEqualTo(2L);

        Page<PracticeSession> page =
                sessionRepository.findAllByOrderByStartedAtDesc(PageRequest.of(0, 10));
        assertThat(page.getContent()).extracting(PracticeSession::getId).contains(session.getId());
    }
}
