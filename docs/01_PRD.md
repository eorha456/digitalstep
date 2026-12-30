# 01_PRD.md — 제품 요구사항 정의서

## 1. 목적
시니어가 실제 키오스크 앞에서 긴장하지 않도록 모의 화면을 단계별로 눌러보며 연습하고, 오터치 횟수·체류시간·결과를 기록으로 확인하는 앱입니다.

## 2. 핵심 요구사항 (`REQ-001 ~ REQ-005`)
- `REQ-001` 시나리오 목록 조회: `ACTIVE` 상태만 `display_order` 오름차순 반환, 0건이면 `"현재 이용 가능한 연습이 없습니다."` 안내
- `REQ-002` 단계 진행: `step_order` 1~5 순차 진행, `expected_target_key` 일치 시에만 다음 단계 이동, 세션 시작 상태 `IN_PROGRESS`, 제한 시간 **300초**
- `REQ-003` 오터치·실수 복구 및 체류시간 기록: `is_correct`, `dwell_time_ms`(0 이상 정수), `tapped_target_key` 저장, 같은 단계 누적 **2회** 오터치 시 힌트 자동 표시(강제 종료 없음)
- `REQ-004` 결과 판정 및 세션 종료: `COMPLETED` / `TIMEOUT` / `ABORTED`, 총 오터치 **3회 이하** `PASSED` / **4회 이상** `RETRY_RECOMMENDED`, 이미 종료된 세션 재종료 시 HTTP `409`
- `REQ-005` 연습 이력 조회: 단일 공용 이력, `started_at` 내림차순, 페이지당 **10건**, 시간대 `Asia/Seoul`, 없는 세션 ID 요청 시 HTTP `404`

## 3. Out of Scope (`OOS-001 ~ OOS-004`)
- `OOS-001`: 로그인 / 회원가입 / 권한 인증
- `OOS-002`: 실제 결제 · PG 연동
- `OOS-003`: 외부 알림 발송 (SMS / 이메일 / 푸시)
- `OOS-004`: 음성(TTS/STT) 엔진 연동 및 iOS 스토어 배포
