# TEAM_ROLES.md — 5인 팀 기능별(Vertical Slice) 역할 분담 가이드

5인 팀과 핵심 요구사항 5개(`REQ-001 ~ REQ-005`)를 1:1로 매핑해, 모든 팀원이 **구현·개선·테스트·문서 커밋·PR 기록**을 균등하게 남기는 실무형 분담표입니다.

## 1. 기능별 담당 표

| 팀원 | 담당 기능 (`REQ`) | 브랜치명 | 핵심 담당 파일 | 커밋/PR 목표 |
| :--- | :--- | :--- | :--- | :--- |
| **1번 (리더)** | `REQ-002` 단계 진행 · 타이머 (+ 공용 테마·시나리오) | `feat/req-002-steps` | `PracticeSessionController.java`(세션 시작), `practice_step_screen.dart`, `app_theme.dart` | 단계 진행·300초 타이머·`TIMEOUT` 흐름 검증·개선, `TC-002` 기록, GitHub 저장소·PR 머지 관리 |
| **2번 (YS님)** | `REQ-001` 시나리오 목록 | `feat/req-001-scenarios` | `ScenarioController.java`, `ScenarioService.java`, `scenario_list_screen.dart` | 시나리오 카드/빈 상태 UI 점검·개선, API·위젯 테스트, `TC-001` 기록 |
| **3번** | `REQ-003` 오터치 · 힌트 · 체류시간 | `feat/req-003-attempts` | `PracticeSessionService.java`(`recordAttempt`), `senior_widgets.dart`(`MistakeFeedbackBanner`) | 오터치 1회/2회 힌트 배너 가독성 개선, 음수 `dwellTimeMs` `400` 검증, `TC-003` 기록 |
| **4번** | `REQ-004` 결과 판정 · 취약 단계 진단 | `feat/req-004-result` | `PracticeSessionService.java`(`completeSession`, `findWeakestStep`), `practice_result_screen.dart` | `PASSED`/`RETRY_RECOMMENDED` 및 `weakestStep` 안내 UI 개선, 재종료 `409` 검증, `TC-004` 기록 |
| **5번** | `REQ-005` 이력 조회 · 실배포 점검 | `feat/req-005-history-deploy` | `PracticeSessionController.java`(이력 조회), `practice_history_screen.dart`, `history_detail_screen.dart`, `app_config.dart`, `docs/05_DEPLOY_GUIDE.md` | 이력 목록·상세 UI 개선, Render+TiDB 배포 설정 점검, `TC-005` 기록 |

## 2. 팀원 공통 Git 작업 규칙 (각자 최소 2~3커밋)

1. 작업 시작 전 최신 `main` 받기: `git checkout main && git pull origin main`
2. 본인 브랜치 생성: `git checkout -b <위 표의 브랜치명>`
3. 본인 담당 파일과 `docs/04_TEST_CASES.md`의 본인 `TC` 줄만 수정
4. PR 올리기 전 확인 체크리스트:
   - [ ] `server/` 수정 시 `.\gradlew.bat test` 통과
   - [ ] `app/` 수정 시 `flutter analyze` 에러 0건
   - [ ] `OOS-001~004` 금지 기능/패키지 미유입
   - [ ] DB 접속 정보·비밀키·API 주소 하드코딩 0건, 빈 `catch` 블록 0건
5. 다른 팀원 1명 확인(Approve) 후 `main`에 머지
