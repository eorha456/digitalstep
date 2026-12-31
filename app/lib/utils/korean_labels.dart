/// 백엔드 영문 키/상태값을 시니어 친화 한글 문구로 변환하는 공용 헬퍼
class KoreanLabels {
  KoreanLabels._();

  static const Map<String, String> _targetKeyLabels = {
    // 카페
    'dine_in': '매장 이용',
    'takeout': '포장 주문',
    'americano_hot': '따뜻한 아메리카노',
    'americano_ice': '아이스 아메리카노',
    'cafe_latte': '카페라떼',
    'size_small': '작은(S)',
    'size_medium': '보통(M)',
    'size_large': '큰(L)',
    'cancel_order': '처음으로',
    'confirm_order': '주문 확인',
    'mock_card_pay': '카드 결제(모의)',
    'mock_coupon_pay': '쿠폰 사용(모의)',
    // 병원
    'first_visit': '초진 접수',
    'revisit': '재진 접수',
    'dept_internal': '내과',
    'dept_ortho': '정형외과',
    'dept_ent': '이비인후과',
    'verify_name_mock': '이름으로 찾기(모의)',
    'verify_card_mock': '신분증 스캔(모의)',
    'cancel_checkin': '처음으로',
    'confirm_checkin': '접수 확인',
    'print_ticket_mock': '접수표 출력(모의)',
    'skip_ticket_mock': '나중에 보기',
    // 패스트푸드
    'dine_in_burger': '매장 식사',
    'takeout_burger': '포장하기',
    'bulgogi_burger': '불고기 버거',
    'cheese_burger': '치즈 버거',
    'chicken_burger': '치킨 버거',
    'single_item': '단품',
    'set_menu': '세트',
    'clear_cart': '취소',
    'order_now': '주문하기',
    'mock_burger_pay': '결제 완료(모의)',
    'mock_point': '포인트 적립(모의)',
  };

  static String targetKey(String key) {
    return _targetKeyLabels[key] ?? key;
  }

  static String sessionStatus(String status) {
    switch (status) {
      case 'IN_PROGRESS':
        return '진행 중';
      case 'COMPLETED':
        return '완료';
      case 'TIMEOUT':
        return '시간 초과';
      case 'ABORTED':
        return '중도 종료';
      default:
        return status;
    }
  }

  static String resultGrade(String? grade) {
    switch (grade) {
      case 'PASSED':
        return '통과';
      case 'RETRY_RECOMMENDED':
        return '재도전 권장';
      default:
        return '진행 중';
    }
  }
}
