# 04_TEST_CASES.md — 테스트 케이스 및 역검증 표 (골격)

| TC ID | REQ ID | 검증 시나리오 | 기대 결과 | 상태 |
| :--- | :--- | :--- | :--- | :--- |
| `TC-001` | `REQ-001` | 활성 시나리오 목록 오름차순 반환 및 0건 시 빈 목록 응답 | HTTP `200`, `display_order` 순 | 통과 (2026-12-30, `ScenarioReq001Tests`·`scenario_list_screen_test.dart`·`GET /api/scenarios` 스모크 검증) |
| `TC-002` | `REQ-002` | 단계 순차 조회, 세션 `IN_PROGRESS` 생성, 없는 ID 요청, `TIMEOUT` 종료 판정 | `201` / `404` / `TIMEOUT`+`RETRY_RECOMMENDED` | Pass (API 테스트) |
| `TC-003` | `REQ-003` | 오터치 2회 시 힌트 노출, `dwell_time_ms < 0` 입력 | 단계 유지·`201` / 음수 `400` | 부분 검증 완료 (2026-12-31, `.\gradlew.bat test` 통과·`RecordAttemptRequest` `@Min(0)` 검증 확인, `MistakeFeedbackBanner`·힌트 미리 보기 버튼/다이얼로그 반영, `flutter analyze`는 로컬 Flutter 미설정으로 리뷰 시 확인 예정) |
| `TC-004` | `REQ-004` | 총 오터치 3회 이하 `PASSED`, 4회 이상 `RETRY_RECOMMENDED`, 재종료 요청 | 판정 일치 / 재종료 `409` | 미실행 |
| `TC-005` | `REQ-005` | 이력 최신순 페이지당 10건 조회, 상세 조회, 없는 ID 요청 | `200` / 없는 ID `404` | 미실행 |
