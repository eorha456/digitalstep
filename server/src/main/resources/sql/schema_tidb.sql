-- TiDB / MySQL 호환 스키마 스크립트 (prod 프로필 ddl-auto: validate 선반영용)
-- 모든 식별자 소문자 snake_case, 예약어 회피, ENUM은 VARCHAR 매핑

CREATE TABLE IF NOT EXISTS kiosk_scenario (
    id BIGINT NOT NULL AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL,
    description VARCHAR(300) NOT NULL,
    scenario_status VARCHAR(20) NOT NULL,
    display_order INT NOT NULL,
    time_limit_seconds INT NOT NULL,
    max_mistakes_for_pass INT NOT NULL,
    created_at DATETIME(6) NOT NULL,
    PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS kiosk_step (
    id BIGINT NOT NULL AUTO_INCREMENT,
    scenario_id BIGINT NOT NULL,
    step_order INT NOT NULL,
    instruction_text VARCHAR(250) NOT NULL,
    expected_target_key VARCHAR(64) NOT NULL,
    hint_text VARCHAR(250) NOT NULL,
    hint_after_mistakes INT NOT NULL,
    options_json TEXT NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_kiosk_step_scenario_order (scenario_id, step_order),
    CONSTRAINT fk_kiosk_step_scenario FOREIGN KEY (scenario_id) REFERENCES kiosk_scenario (id)
);

CREATE TABLE IF NOT EXISTS practice_session (
    id BIGINT NOT NULL AUTO_INCREMENT,
    scenario_id BIGINT NOT NULL,
    session_status VARCHAR(20) NOT NULL,
    result_grade VARCHAR(30) NULL,
    current_step_order INT NOT NULL,
    total_mistake_count INT NOT NULL,
    total_duration_ms BIGINT NOT NULL,
    started_at DATETIME(6) NOT NULL,
    completed_at DATETIME(6) NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_practice_session_scenario FOREIGN KEY (scenario_id) REFERENCES kiosk_scenario (id)
);

CREATE TABLE IF NOT EXISTS step_attempt_log (
    id BIGINT NOT NULL AUTO_INCREMENT,
    session_id BIGINT NOT NULL,
    step_order INT NOT NULL,
    tapped_target_key VARCHAR(64) NOT NULL,
    is_correct BOOLEAN NOT NULL,
    dwell_time_ms BIGINT NOT NULL,
    attempted_at DATETIME(6) NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_step_attempt_log_session FOREIGN KEY (session_id) REFERENCES practice_session (id)
);
