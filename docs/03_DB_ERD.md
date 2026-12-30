# 03_DB_ERD.md — 데이터베이스 설계서

H2(`MODE=MySQL`) 및 TiDB(MySQL 호환) 공용 규칙:
- 모든 테이블·컬럼명은 소문자 `snake_case`
- 예약어 충돌 방지 (`step_order`, `expected_target_key`, `scenario_status`, `session_status`)
- 모든 JPA `@Enumerated`는 `EnumType.STRING` 고정
- 정렬 로직은 PK(`id`) 대신 `display_order`, `step_order`, `started_at` 사용

## 1. ER 다이어그램

```mermaid
erDiagram
    kiosk_scenario ||--o{ kiosk_step : "has steps"
    kiosk_scenario ||--o{ practice_session : "practiced in"
    practice_session ||--o{ step_attempt_log : "records"

    kiosk_scenario {
        BIGINT id PK
        VARCHAR_100 title
        VARCHAR_300 description
        VARCHAR_20 scenario_status "ACTIVE | INACTIVE"
        INT display_order
        INT time_limit_seconds "기본 300"
        INT max_mistakes_for_pass "기본 3"
        DATETIME created_at
    }

    kiosk_step {
        BIGINT id PK
        BIGINT scenario_id FK
        INT step_order "1..N (scenario_id+step_order UNIQUE)"
        VARCHAR_250 instruction_text
        VARCHAR_64 expected_target_key
        VARCHAR_250 hint_text
        INT hint_after_mistakes "기본 2"
        TEXT options_json
    }

    practice_session {
        BIGINT id PK
        BIGINT scenario_id FK
        VARCHAR_20 session_status "IN_PROGRESS | COMPLETED | TIMEOUT | ABORTED"
        VARCHAR_30 result_grade "PASSED | RETRY_RECOMMENDED | NULL"
        INT current_step_order "기본 1"
        INT total_mistake_count "기본 0"
        BIGINT total_duration_ms "기본 0"
        DATETIME started_at
        DATETIME completed_at "NULL 가능"
    }

    step_attempt_log {
        BIGINT id PK
        BIGINT session_id FK
        INT step_order
        VARCHAR_64 tapped_target_key
        BOOLEAN is_correct
        BIGINT dwell_time_ms "0 이상"
        DATETIME attempted_at
    }
```

## 2. 초기 시드 데이터 (`server/src/main/resources/data.sql`)
- `local` 프로필에서만 `spring.sql.init.mode: always` + `defer-datasource-initialization: true`로 자동 적재
- `카페 주문 연습` (`ACTIVE`, `display_order=1`, `time_limit_seconds=300`, `max_mistakes_for_pass=3`) 1건과 5개 단계(`dine_in` → `americano_hot` → `size_medium` → `confirm_order` → `mock_card_pay`)
- `prod`(TiDB)는 `ddl-auto: validate`이므로 별도 SQL 스크립트로 선반영
