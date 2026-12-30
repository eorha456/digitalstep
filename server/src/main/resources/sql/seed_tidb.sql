-- TiDB / MySQL 초기 카페 주문 시나리오 시드 데이터 (최초 1회만 실행)
INSERT INTO kiosk_scenario (
    title,
    description,
    scenario_status,
    display_order,
    time_limit_seconds,
    max_mistakes_for_pass,
    created_at
) VALUES (
    '카페 주문 연습',
    '매장 이용 선택부터 메뉴, 옵션, 주문 확인, 모의 결제까지 5단계로 연습합니다.',
    'ACTIVE',
    1,
    300,
    3,
    NOW()
);

INSERT INTO kiosk_step (
    scenario_id,
    step_order,
    instruction_text,
    expected_target_key,
    hint_text,
    hint_after_mistakes,
    options_json
) VALUES (
    (SELECT id FROM kiosk_scenario WHERE display_order = 1 LIMIT 1),
    1,
    '매장에서 드시려면 "매장 이용" 버튼을 눌러주세요.',
    'dine_in',
    '화면 왼쪽의 큰 버튼 "매장 이용"을 눌러주세요.',
    2,
    '[{"key":"dine_in","label":"매장 이용"},{"key":"takeout","label":"포장 주문"}]'
);

INSERT INTO kiosk_step (
    scenario_id,
    step_order,
    instruction_text,
    expected_target_key,
    hint_text,
    hint_after_mistakes,
    options_json
) VALUES (
    (SELECT id FROM kiosk_scenario WHERE display_order = 1 LIMIT 1),
    2,
    '"따뜻한 아메리카노" 메뉴를 선택해 주세요.',
    'americano_hot',
    '빨간색 표시가 있는 "따뜻한 아메리카노" 버튼을 눌러주세요.',
    2,
    '[{"key":"americano_hot","label":"따뜻한 아메리카노"},{"key":"americano_ice","label":"아이스 아메리카노"},{"key":"cafe_latte","label":"카페라떼"}]'
);

INSERT INTO kiosk_step (
    scenario_id,
    step_order,
    instruction_text,
    expected_target_key,
    hint_text,
    hint_after_mistakes,
    options_json
) VALUES (
    (SELECT id FROM kiosk_scenario WHERE display_order = 1 LIMIT 1),
    3,
    '음료 크기를 "보통(M)"으로 선택해 주세요.',
    'size_medium',
    '가운데에 있는 "보통(M)" 버튼을 눌러주세요.',
    2,
    '[{"key":"size_small","label":"작은(S)"},{"key":"size_medium","label":"보통(M)"},{"key":"size_large","label":"큰(L)"}]'
);

INSERT INTO kiosk_step (
    scenario_id,
    step_order,
    instruction_text,
    expected_target_key,
    hint_text,
    hint_after_mistakes,
    options_json
) VALUES (
    (SELECT id FROM kiosk_scenario WHERE display_order = 1 LIMIT 1),
    4,
    '주문 내용을 확인한 뒤 "주문 확인" 버튼을 눌러주세요.',
    'confirm_order',
    '다음 단계로 넘어가려면 "주문 확인" 버튼을 눌러주세요.',
    2,
    '[{"key":"cancel_order","label":"처음으로"},{"key":"confirm_order","label":"주문 확인"}]'
);

INSERT INTO kiosk_step (
    scenario_id,
    step_order,
    instruction_text,
    expected_target_key,
    hint_text,
    hint_after_mistakes,
    options_json
) VALUES (
    (SELECT id FROM kiosk_scenario WHERE display_order = 1 LIMIT 1),
    5,
    '연습용 "카드 결제(모의)" 버튼을 눌러 주문을 완료해 주세요.',
    'mock_card_pay',
    '실제 결제는 되지 않습니다. "카드 결제(모의)" 버튼을 눌러주세요.',
    2,
    '[{"key":"mock_card_pay","label":"카드 결제(모의)"},{"key":"mock_coupon_pay","label":"쿠폰 사용(모의)"}]'
);
