# 02_API_SPEC.md — REST API 명세서

공통 시간대: `Asia/Seoul`

## 공통 에러 응답 규격
```json
{
  "code": "SCENARIO_NOT_FOUND",
  "message": "시나리오를 찾을 수 없습니다.",
  "timestamp": "2026-12-30T20:05:00"
}
```

| HTTP | code | 발생 상황 |
| :--- | :--- | :--- |
| `400` | `INVALID_REQUEST` | 필수값 누락, `dwellTimeMs < 0`, `stepOrder < 1` 등 검증 실패 |
| `404` | `SCENARIO_NOT_FOUND` / `STEP_NOT_FOUND` / `SESSION_NOT_FOUND` | 존재하지 않는 ID 조회/요청 |
| `409` | `SESSION_ALREADY_CLOSED` | 이미 종료된 세션에 시도 기록 또는 재종료 요청 |
| `500` | `INTERNAL_ERROR` | 예상치 못한 서버 오류 |

## 엔드포인트 목록

| REQ ID | Method | Path | 요청 Body / Query | 응답 / 상태 코드 |
| :--- | :--- | :--- | :--- | :--- |
| `REQ-001` | `GET` | `/api/scenarios` | 없음 | `200` `List<ScenarioResponse>` (`ACTIVE` 오름차순) |
| `REQ-002` | `GET` | `/api/scenarios/{id}/steps` | `id` | `200` `List<StepResponse>` / `404` |
| `REQ-002` | `POST` | `/api/sessions` | `{ "scenarioId": 1 }` | `201` `SessionSummaryResponse` (`IN_PROGRESS`) / `400` / `404` |
| `REQ-003` | `POST` | `/api/sessions/{sessionId}/attempts` | `{ "stepOrder": 1, "tappedTargetKey": "dine_in", "dwellTimeMs": 1200 }` | `201` `AttemptResponse` (오터치 2회 이상 `showHint: true`) / `400` / `404` / `409` |
| `REQ-004` | `POST` | `/api/sessions/{sessionId}/complete` | 선택: `{ "requestedStatus": "ABORTED" }` | `200` `CompleteSessionResponse` (`PASSED`/`RETRY_RECOMMENDED` + `weakestStep`) / `404` / `409` |
| `REQ-005` | `GET` | `/api/sessions` | `?page=0&size=10` | `200` `PagedSessionResponse` (최신순) |
| `REQ-005` | `GET` | `/api/sessions/{sessionId}` | `sessionId` | `200` `SessionDetailResponse` (세션 + `attempts` + `weakestStep`) / `404` |
