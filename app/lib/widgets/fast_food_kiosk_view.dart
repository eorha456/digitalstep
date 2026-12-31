import 'package:flutter/material.dart';
import '../models/scenario_models.dart';
import '../widgets/senior_widgets.dart';

/// 맥도날드 키오스크 감성 전용 컬러 상수 (추가 패키지 없이 기본 Flutter SDK만 사용)
class _McColors {
  static const Color red = Color(0xFFDA291C);
  static const Color darkRed = Color(0xFFB31D13);
  static const Color yellow = Color(0xFFFFC72C);
  static const Color charcoal = Color(0xFF202020);
  static const Color surface = Color(0xFFF6F6F6);
  static const Color green = Color(0xFF2E7D32);
}

class FastFoodMenuMeta {
  final int price;
  final int kcal;
  final String badge;
  final String detail;
  final IconData icon;

  const FastFoodMenuMeta({
    required this.price,
    required this.kcal,
    required this.badge,
    required this.detail,
    required this.icon,
  });

  static FastFoodMenuMeta resolve(String key) {
    switch (key) {
      case 'dine_in_burger':
        return const FastFoodMenuMeta(
          price: 0,
          kcal: 0,
          badge: '매장',
          detail: '트레이에 담아 드려요',
          icon: Icons.restaurant,
        );
      case 'takeout_burger':
        return const FastFoodMenuMeta(
          price: 0,
          kcal: 0,
          badge: '포장',
          detail: '종이봉투에 포장해 드려요',
          icon: Icons.shopping_bag,
        );
      case 'bulgogi_burger':
        return const FastFoodMenuMeta(
          price: 4800,
          kcal: 409,
          badge: 'BEST',
          detail: '달콤한 한국식 불고기 소스 + 양상추 + 마요네즈',
          icon: Icons.lunch_dining,
        );
      case 'cheese_burger':
        return const FastFoodMenuMeta(
          price: 4500,
          kcal: 317,
          badge: '인기',
          detail: '100% 순쇠고기 패티 + 고소한 체다 치즈 + 피클',
          icon: Icons.fastfood,
        );
      case 'chicken_burger':
        return const FastFoodMenuMeta(
          price: 5000,
          kcal: 495,
          badge: 'NEW',
          detail: '바삭한 치킨 패티 + 신선한 양상추 + 특제 소스',
          icon: Icons.kebab_dining,
        );
      case 'single_item':
        return const FastFoodMenuMeta(
          price: 0,
          kcal: 0,
          badge: '단품',
          detail: '버거만 가볍게 주문해요',
          icon: Icons.lunch_dining_outlined,
        );
      case 'set_menu':
        return const FastFoodMenuMeta(
          price: 2000,
          kcal: 420,
          badge: '추천',
          detail: '후렌치 후라이(M) + 탄산음료(M) 포함',
          icon: Icons.fastfood,
        );
      case 'order_now':
        return const FastFoodMenuMeta(
          price: 0,
          kcal: 0,
          badge: '주문',
          detail: '세부 옵션 확인 후 결제로 이동',
          icon: Icons.check_circle,
        );
      case 'clear_cart':
        return const FastFoodMenuMeta(
          price: 0,
          kcal: 0,
          badge: '취소',
          detail: '장바구니를 비우고 처음으로',
          icon: Icons.delete_outline,
        );
      case 'mock_burger_pay':
        return const FastFoodMenuMeta(
          price: 0,
          kcal: 0,
          badge: '모의 결제',
          detail: '실제 요금은 청구되지 않습니다',
          icon: Icons.credit_card,
        );
      case 'mock_point':
        return const FastFoodMenuMeta(
          price: 0,
          kcal: 0,
          badge: '모의 적립',
          detail: '멤버십 포인트 적립 연습',
          icon: Icons.qr_code_2,
        );
      default:
        return const FastFoodMenuMeta(
          price: 0,
          kcal: 0,
          badge: '선택',
          detail: '원하는 항목을 눌러주세요',
          icon: Icons.touch_app,
        );
    }
  }
}

class FastFoodKioskView extends StatefulWidget {
  final Scenario scenario;
  final KioskStepModel step;
  final int stepIndex;
  final int totalSteps;
  final int remainingSeconds;
  final bool isTimeWarning;
  final int totalMistakes;
  final String? feedbackMessage;
  final bool showHint;
  final bool submitting;
  final List<String> selectedHistory;
  final ValueChanged<StepOption> onOptionTapped;
  final VoidCallback onAbort;

  const FastFoodKioskView({
    super.key,
    required this.scenario,
    required this.step,
    required this.stepIndex,
    required this.totalSteps,
    required this.remainingSeconds,
    required this.isTimeWarning,
    required this.totalMistakes,
    required this.feedbackMessage,
    required this.showHint,
    required this.submitting,
    required this.selectedHistory,
    required this.onOptionTapped,
    required this.onAbort,
  });

  @override
  State<FastFoodKioskView> createState() => _FastFoodKioskViewState();
}

class _FastFoodKioskViewState extends State<FastFoodKioskView> {
  int _quantity = 1;
  String _selectedSide = '후렌치 후라이(M)';
  String _selectedDrink = '코카콜라(M)';
  String _iceLevel = '얼음 보통';
  final Set<String> _excludedIngredients = {};
  int _estimatedUnitPrice = 0;

  static const List<String> _sides = [
    '후렌치 후라이(M)',
    '코울슬로',
    '콘샐러드',
  ];
  static const List<String> _drinks = [
    '코카콜라(M)',
    '스프라이트(M)',
    '아이스 아메리카노',
  ];
  static const List<String> _iceOptions = ['얼음 보통', '얼음 적게', '얼음 없이'];
  static const List<String> _ingredients = ['피클 빼기', '양파 빼기', '소스 적게'];

  static const List<({String label, IconData icon})> _sidebarCategories = [
    (label: '식사 장소', icon: Icons.storefront),
    (label: '버거 메뉴', icon: Icons.lunch_dining),
    (label: '세부 주문', icon: Icons.tune),
    (label: '주문 확인', icon: Icons.receipt_long),
    (label: '결제하기', icon: Icons.credit_card),
  ];

  void _handleOptionTap(StepOption option) {
    final meta = FastFoodMenuMeta.resolve(option.key);
    if (option.key == 'bulgogi_burger' ||
        option.key == 'cheese_burger' ||
        option.key == 'chicken_burger') {
      setState(() => _estimatedUnitPrice = meta.price);
    } else if (option.key == 'set_menu' && _estimatedUnitPrice < 6500) {
      setState(() => _estimatedUnitPrice += meta.price);
    }
    widget.onOptionTapped(option);
  }

  int get _totalPrice {
    final base = _estimatedUnitPrice == 0 ? 4800 : _estimatedUnitPrice;
    final sideExtra = _selectedSide == '콘샐러드' ? 300 : 0;
    return (base + sideExtra) * _quantity;
  }

  String _formatWon(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buffer.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return '₩$buffer';
  }

  @override
  Widget build(BuildContext context) {
    final progressValue = (widget.stepIndex + 1) / widget.totalSteps;
    final isPlaceStep = widget.stepIndex == 0;
    final isDetailStep = widget.stepIndex == 2;
    final isConfirmStep = widget.stepIndex == widget.totalSteps - 2;
    final isPaymentStep = widget.stepIndex == widget.totalSteps - 1;

    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Container(
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _McColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.black, width: 6),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black54,
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  children: [
                    _buildTopHeader(),
                    LinearProgressIndicator(
                      value: progressValue,
                      minHeight: 7,
                      backgroundColor: const Color(0xFFE0E0E0),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(_McColors.yellow),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          if (!isPlaceStep) _buildCategorySidebar(),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildMissionStrip(),
                                  if (widget.isTimeWarning) ...[
                                    const SizedBox(height: 10),
                                    const MistakeFeedbackBanner(
                                      message: '시간이 1분 이내로 남았습니다. 천천히 마무리해 주세요.',
                                      showHint: false,
                                    ),
                                  ],
                                  if (widget.feedbackMessage != null) ...[
                                    const SizedBox(height: 10),
                                    MistakeFeedbackBanner(
                                      message: widget.feedbackMessage!,
                                      showHint: widget.showHint,
                                    ),
                                  ],
                                  const SizedBox(height: 14),
                                  if (isDetailStep) ...[
                                    _buildCustomizationPanel(),
                                    const SizedBox(height: 16),
                                  ],
                                  if (isConfirmStep) ...[
                                    _buildOrderReceiptCard(),
                                    const SizedBox(height: 16),
                                  ],
                                  if (isPaymentStep) ...[
                                    _buildPaymentTerminal(),
                                    const SizedBox(height: 16),
                                  ],
                                  _buildMenuCards(isPlaceStep: isPlaceStep),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildBottomOrderBar(isConfirmStep: isConfirmStep),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    final mins = widget.remainingSeconds ~/ 60;
    final secs = (widget.remainingSeconds % 60).toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: _McColors.red,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: _McColors.yellow,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                'M',
                style: TextStyle(
                  color: _McColors.red,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '맥스텝 버거 키오스크',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '${widget.step.stepOrder}/${widget.totalSteps}단계 · 주문 연습 모드',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: widget.isTimeWarning ? Colors.black : _McColors.darkRed,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, color: _McColors.yellow, size: 16),
                const SizedBox(width: 4),
                Text(
                  '$mins:$secs',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: widget.totalMistakes > 0
                  ? _McColors.yellow
                  : _McColors.darkRed,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '실수 ${widget.totalMistakes}',
              style: TextStyle(
                color:
                    widget.totalMistakes > 0 ? Colors.black87 : Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySidebar() {
    return Container(
      width: 96,
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 10),
          ..._sidebarCategories.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = entry.value;
            final active = idx == widget.stepIndex;
            final done = idx < widget.stepIndex;
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              decoration: BoxDecoration(
                color: active
                    ? _McColors.yellow
                    : (done ? const Color(0xFFEFF7EE) : Colors.transparent),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: active ? _McColors.red : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    done ? Icons.check_circle : item.icon,
                    size: 24,
                    color: active
                        ? _McColors.red
                        : (done ? _McColors.green : Colors.black45),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w900 : FontWeight.w600,
                      color: active ? Colors.black : Colors.black54,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMissionStrip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _McColors.yellow, width: 2.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _McColors.red,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '주문 안내',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.step.instructionText,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomizationPanel() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '세부 주문 옵션 (자유롭게 눌러보세요)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: _quantity > 1
                        ? () => setState(() => _quantity -= 1)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                    color: _McColors.red,
                  ),
                  Text(
                    '$_quantity개',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  IconButton(
                    onPressed: _quantity < 5
                        ? () => setState(() => _quantity += 1)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                    color: _McColors.red,
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 16),
          const Text('사이드 선택',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _sides.map((side) {
              final selected = _selectedSide == side;
              return ChoiceChip(
                label: Text(side == '콘샐러드' ? '$side (+₩300)' : side),
                selected: selected,
                selectedColor: _McColors.yellow,
                onSelected: (_) => setState(() => _selectedSide = side),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          const Text('음료 & 얼음량 선택',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _drinks.map((drink) {
              final selected = _selectedDrink == drink;
              return ChoiceChip(
                label: Text(drink),
                selected: selected,
                selectedColor: _McColors.yellow,
                onSelected: (_) => setState(() => _selectedDrink = drink),
              );
            }).toList(),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: _iceOptions.map((ice) {
              final selected = _iceLevel == ice;
              return ChoiceChip(
                label: Text(ice),
                selected: selected,
                selectedColor: const Color(0xFFDCEBFF),
                onSelected: (_) => setState(() => _iceLevel = ice),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          const Text('재료 변경 (선택)',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: _ingredients.map((item) {
              final selected = _excludedIngredients.contains(item);
              return FilterChip(
                label: Text(item),
                selected: selected,
                selectedColor: const Color(0xFFFFE0B2),
                onSelected: (checked) {
                  setState(() {
                    if (checked) {
                      _excludedIngredients.add(item);
                    } else {
                      _excludedIngredients.remove(item);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderReceiptCard() {
    final excludedText = _excludedIngredients.isEmpty
        ? '기본 레시피'
        : _excludedIngredients.join(', ');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _McColors.red.withValues(alpha: 0.4), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.receipt_long, color: _McColors.red),
              SizedBox(width: 8),
              Text(
                '주문 내역 확인',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const Divider(height: 18),
          _receiptRow('진행 내역', widget.selectedHistory.join(' → ')),
          _receiptRow('수량', '$_quantity개'),
          _receiptRow('사이드', _selectedSide),
          _receiptRow('음료', '$_selectedDrink ($_iceLevel)'),
          _receiptRow('재료 변경', excludedText),
          const Divider(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '결제 예정 금액',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              Text(
                _formatWon(_totalPrice),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: _McColors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _receiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentTerminal() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _McColors.charcoal,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.credit_card, color: _McColors.yellow, size: 38),
              SizedBox(width: 12),
              Icon(Icons.phone_android, color: Colors.white, size: 34),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '총 결제 금액 ${_formatWon(_totalPrice)} (모의 결제)',
            style: const TextStyle(
              color: _McColors.yellow,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '카드를 아래 투입구 방향으로 꽂아주세요 (실제 결제되지 않음)',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          const Icon(Icons.arrow_downward, color: _McColors.yellow, size: 32),
          Container(
            width: 180,
            height: 10,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _McColors.yellow, width: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCards({required bool isPlaceStep}) {
    final options = widget.step.options;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = options.length == 2
            ? 2
            : (constraints.maxWidth >= 500 ? 3 : 2);
        const spacing = 12.0;
        final cardWidth =
            (constraints.maxWidth - spacing * (cols - 1)) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: options.map((option) {
            final meta = FastFoodMenuMeta.resolve(option.key);
            final isDanger = option.key == 'clear_cart';
            return SizedBox(
              width: cardWidth,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                elevation: 3,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap:
                      widget.submitting ? null : () => _handleOptionTap(option),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: isPlaceStep ? 28 : 16,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDanger
                            ? Colors.black26
                            : _McColors.red.withValues(alpha: 0.25),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isDanger
                                  ? Colors.black12
                                  : (meta.badge == 'BEST'
                                      ? _McColors.red
                                      : _McColors.yellow),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              meta.badge,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: meta.badge == 'BEST'
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: isPlaceStep ? 86 : 64,
                          height: isPlaceStep ? 86 : 64,
                          decoration: BoxDecoration(
                            color: isDanger
                                ? const Color(0xFFEEEEEE)
                                : const Color(0xFFFFF8E1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            meta.icon,
                            size: isPlaceStep ? 48 : 36,
                            color: isDanger ? Colors.black54 : _McColors.red,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          option.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isPlaceStep ? 22 : 18,
                            fontWeight: FontWeight.w900,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          meta.detail,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Colors.black54,
                          ),
                        ),
                        if (meta.price > 0 || meta.kcal > 0) ...[
                          const SizedBox(height: 8),
                          Text(
                            '${meta.price > 0 ? _formatWon(meta.price) : ""}'
                            '${meta.price > 0 && meta.kcal > 0 ? " · " : ""}'
                            '${meta.kcal > 0 ? "${meta.kcal}kcal" : ""}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: _McColors.red,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildBottomOrderBar({required bool isConfirmStep}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: _McColors.charcoal,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _McColors.yellow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$_quantity',
              style: const TextStyle(
                color: Colors.black,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '예상 결제 금액  ${_formatWon(_totalPrice)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  widget.selectedHistory.isEmpty
                      ? '식사 장소와 메뉴를 선택해 주세요'
                      : '${widget.selectedHistory.join(' · ')} | $_selectedSide · $_selectedDrink',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          OutlinedButton(
            onPressed: widget.submitting ? null : widget.onAbort,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white38),
            ),
            child: const Text('처음으로'),
          ),
        ],
      ),
    );
  }
}
