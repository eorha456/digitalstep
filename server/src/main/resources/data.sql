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
    CURRENT_TIMESTAMP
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
    (SELECT id FROM kiosk_scenario WHERE display_order = 1),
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
    (SELECT id FROM kiosk_scenario WHERE display_order = 1),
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
    (SELECT id FROM kiosk_scenario WHERE display_order = 1),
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
    (SELECT id FROM kiosk_scenario WHERE display_order = 1),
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
    (SELECT id FROM kiosk_scenario WHERE display_order = 1),
    5,
    '연습용 "카드 결제(모의)" 버튼을 눌러 주문을 완료해 주세요.',
    'mock_card_pay',
    '실제 결제는 되지 않습니다. "카드 결제(모의)" 버튼을 눌러주세요.',
    2,
    '[{"key":"mock_card_pay","label":"카드 결제(모의)"},{"key":"mock_coupon_pay","label":"쿠폰 사용(모의)"}]'
);

-- 시나리오 2: 병원 접수 연습 (보통 난이도)
INSERT INTO kiosk_scenario (
    title,
    description,
    scenario_status,
    display_order,
    time_limit_seconds,
    max_mistakes_for_pass,
    created_at
) VALUES (
    '병원 접수 연습',
    '진료 과목 선택부터 본인 확인, 접수 완료까지 5단계로 연습합니다.',
    'ACTIVE',
    2,
    300,
    2,
    CURRENT_TIMESTAMP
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
    (SELECT id FROM kiosk_scenario WHERE display_order = 2),
    1,
    '처음 오셨다면 "초진 접수" 버튼을 눌러주세요.',
    'first_visit',
    '화면의 "초진 접수" 버튼을 눌러주세요.',
    2,
    '[{"key":"first_visit","label":"초진 접수"},{"key":"revisit","label":"재진 접수"}]'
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
    (SELECT id FROM kiosk_scenario WHERE display_order = 2),
    2,
    '진료 과목에서 "내과"를 선택해 주세요.',
    'dept_internal',
    '첫 번째 버튼인 "내과"를 눌러주세요.',
    2,
    '[{"key":"dept_internal","label":"내과"},{"key":"dept_ortho","label":"정형외과"},{"key":"dept_ent","label":"이비인후과"}]'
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
    (SELECT id FROM kiosk_scenario WHERE display_order = 2),
    3,
    '본인 확인 방식으로 "이름으로 찾기(모의)"를 선택해 주세요.',
    'verify_name_mock',
    '실제 개인정보는 입력하지 않습니다. "이름으로 찾기(모의)" 버튼을 눌러주세요.',
    2,
    '[{"key":"verify_name_mock","label":"이름으로 찾기(모의)"},{"key":"verify_card_mock","label":"신분증 스캔(모의)"}]'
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
    (SELECT id FROM kiosk_scenario WHERE display_order = 2),
    4,
    '접수 내용을 확인한 뒤 "접수 확인" 버튼을 눌러주세요.',
    'confirm_checkin',
    '오른쪽의 "접수 확인" 버튼을 눌러주세요.',
    2,
    '[{"key":"cancel_checkin","label":"처음으로"},{"key":"confirm_checkin","label":"접수 확인"}]'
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
    (SELECT id FROM kiosk_scenario WHERE display_order = 2),
    5,
    '대기표 발권을 위해 "접수표 출력(모의)" 버튼을 눌러주세요.',
    'print_ticket_mock',
    '"접수표 출력(모의)" 버튼을 누르면 연습이 완료됩니다.',
    2,
    '[{"key":"print_ticket_mock","label":"접수표 출력(모의)"},{"key":"skip_ticket_mock","label":"나중에 보기"}]'
);

-- 시나리오 3: 패스트푸드 주문 연습 (쉬움 난이도)
INSERT INTO kiosk_scenario (
    title,
    description,
    scenario_status,
    display_order,
    time_limit_seconds,
    max_mistakes_for_pass,
    created_at
) VALUES (
    '패스트푸드 주문 연습',
    '식사 장소 선택부터 버거 메뉴, 세트 구성, 확인, 모의 결제까지 연습합니다.',
    'ACTIVE',
    3,
    300,
    3,
    CURRENT_TIMESTAMP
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
    (SELECT id FROM kiosk_scenario WHERE display_order = 3),
    1,
    '집으로 가져가시려면 "포장하기" 버튼을 눌러주세요.',
    'takeout_burger',
    '두 번째 버튼인 "포장하기"를 눌러주세요.',
    2,
    '[{"key":"dine_in_burger","label":"매장 식사"},{"key":"takeout_burger","label":"포장하기"}]'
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
    (SELECT id FROM kiosk_scenario WHERE display_order = 3),
    2,
    '"불고기 버거"를 선택해 주세요.',
    'bulgogi_burger',
    '첫 번째 메뉴인 "불고기 버거" 버튼을 눌러주세요.',
    2,
    '[{"key":"bulgogi_burger","label":"불고기 버거"},{"key":"cheese_burger","label":"치즈 버거"},{"key":"chicken_burger","label":"치킨 버거"}]'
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
    (SELECT id FROM kiosk_scenario WHERE display_order = 3),
    3,
    '"단품"과 "세트" 중 "단품"을 선택해 주세요.',
    'single_item',
    '버거만 주문하려면 "단품" 버튼을 눌러주세요.',
    2,
    '[{"key":"single_item","label":"단품"},{"key":"set_menu","label":"세트"}]'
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
    (SELECT id FROM kiosk_scenario WHERE display_order = 3),
    4,
    '장바구니를 확인한 뒤 "주문하기" 버튼을 눌러주세요.',
    'order_now',
    '다음 단계로 가려면 "주문하기" 버튼을 눌러주세요.',
    2,
    '[{"key":"clear_cart","label":"취소"},{"key":"order_now","label":"주문하기"}]'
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
    (SELECT id FROM kiosk_scenario WHERE display_order = 3),
    5,
    '연습용 "결제 완료(모의)" 버튼을 눌러 주문을 마쳐주세요.',
    'mock_burger_pay',
    '실제 결제는 되지 않습니다. "결제 완료(모의)" 버튼을 눌러주세요.',
    2,
    '[{"key":"mock_burger_pay","label":"결제 완료(모의)"},{"key":"mock_point","label":"포인트 적립(모의)"}]'
);
