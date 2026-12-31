import 'package:flutter/material.dart';
import '../models/scenario_models.dart';
import '../widgets/senior_widgets.dart';

/// 메가MGC커피 키오스크 시그니처 컬러 (추가 패키지 없이 기본 Flutter SDK만 사용)
class _MegaColors {
  static const Color yellow = Color(0xFFFDD000);
  static const Color darkYellow = Color(0xFFE5BA00);
  static const Color black = Color(0xFF1C1C1C);
  static const Color darkBar = Color(0xFF262626);
  static const Color surface = Color(0xFFF4F4F4);
  static const Color hotRed = Color(0xFFD32F2F);
  static const Color iceBlue = Color(0xFF1976D2);
}

class MegaMenuMeta {
  final int price;
  final String tag;
  final Color tagColor;
  final String detail;
  final IconData icon;

  const MegaMenuMeta({
    required this.price,
    required this.tag,
    required this.tagColor,
    required this.detail,
    required this.icon,
  });

  static MegaMenuMeta resolve(String key) {
    switch (key) {
      case 'dine_in':
        return const MegaMenuMeta(
          price: 0,
          tag: '매장',
          tagColor: _MegaColors.black,
          detail: '다회용 컵으로 매장에서 이용',
          icon: Icons.storefront,
        );
      case 'takeout':
        return const MegaMenuMeta(
          price: 0,
          tag: '포장',
          tagColor: _MegaColors.iceBlue,
          detail: '일회용 컵으로 포장하기',
          icon: Icons.takeout_dining,
        );
      case 'americano_hot':
        return const MegaMenuMeta(
          price: 2000,
          tag: 'HOT · BEST',
          tagColor: _MegaColors.hotRed,
          detail: '24oz 대용량 · 진한 에스프레소',
          icon: Icons.coffee,
        );
      case 'americano_ice':
        return const MegaMenuMeta(
          price: 2000,
          tag: 'ICE · 인기',
          tagColor: _MegaColors.iceBlue,
          detail: '24oz 대용량 · 시원한 아메리카노',
          icon: Icons.local_drink,
        );
      case 'cafe_latte':
        return const MegaMenuMeta(
          price: 2900,
          tag: '추천',
          tagColor: Color(0xFF6D4C41),
          detail: '24oz 대용량 · 고소한 우유 라떼',
          icon: Icons.emoji_food_beverage,
        );
      case 'size_small':
        return const MegaMenuMeta(
          price: 0,
          tag: '기본(S)',
          tagColor: Colors.black54,
          detail: '가볍게 즐기는 기본 용량',
          icon: Icons.local_cafe_outlined,
        );
      case 'size_medium':
        return const MegaMenuMeta(
          price: 0,
          tag: '보통(M) · 추천',
          tagColor: _MegaColors.black,
          detail: '가장 많이 선택하는 사이즈',
          icon: Icons.local_cafe,
        );
      case 'size_large':
        return const MegaMenuMeta(
          price: 1000,
          tag: '메가(L)',
          tagColor: _MegaColors.hotRed,
          detail: '넉넉한 메가 사이즈 업 (+1,000원)',
          icon: Icons.free_breakfast,
        );
      case 'confirm_order':
        return const MegaMenuMeta(
          price: 0,
          tag: '다음',
          tagColor: _MegaColors.black,
          detail: '주문 내역 확인 후 결제로 이동',
          icon: Icons.check_circle,
        );
      case 'cancel_order':
        return const MegaMenuMeta(
          price: 0,
          tag: '취소',
          tagColor: Colors.black45,
          detail: '장바구니를 비우고 처음으로',
          icon: Icons.restart_alt,
        );
      case 'mock_card_pay':
        return const MegaMenuMeta(
          price: 0,
          tag: '모의 결제',
          tagColor: _MegaColors.black,
          detail: '실제 요금은 청구되지 않습니다',
          icon: Icons.credit_card,
        );
      case 'mock_coupon_pay':
        return const MegaMenuMeta(
          price: 0,
          tag: '모의',
          tagColor: Color(0xFF455A64),
          detail: '모바일 쿠폰/기프티콘 연습',
          icon: Icons.qr_code_2,
        );
      default:
        return const MegaMenuMeta(
          price: 0,
          tag: '선택',
          tagColor: _MegaColors.black,
          detail: '버튼을 눌러 선택해 주세요',
          icon: Icons.touch_app,
        );
    }
  }
}

class MegaCoffeeKioskView extends StatefulWidget {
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

  const MegaCoffeeKioskView({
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
  State<MegaCoffeeKioskView> createState() => _MegaCoffeeKioskViewState();
}

class _MegaCoffeeKioskViewState extends State<MegaCoffeeKioskView> {
  int _quantity = 1;
  int _basePrice = 0;
  int _sizeExtra = 0;
  String _shotOption = '기본 (2샷)';
  String _iceOption = '얼음 보통';
  final Set<String> _syrupOptions = {};

  static const List<String> _tabs = [
    '매장/포장',
    '커피 메뉴',
    '음료 옵션',
    '주문 확인',
    '결제하기',
  ];
  static const List<String> _shots = ['연하게 (1샷)', '기본 (2샷)', '샷 추가 (+500원)'];
  static const List<String> _ices = ['얼음 적게', '얼음 보통', '얼음 많이'];
  static const List<String> _extras = [
    '헤이즐넛 시럽 (+500원)',
    '바닐라 시럽 (+500원)',
    '저지방 우유 변경',
  ];

  void _handleOptionTap(StepOption option) {
    final meta = MegaMenuMeta.resolve(option.key);
    if (option.key == 'americano_hot' ||
        option.key == 'americano_ice' ||
        option.key == 'cafe_latte') {
      setState(() => _basePrice = meta.price);
    } else if (option.key == 'size_small' ||
        option.key == 'size_medium' ||
        option.key == 'size_large') {
      setState(() => _sizeExtra = meta.price);
    }
    widget.onOptionTapped(option);
  }

  int get _totalPrice {
    final base = _basePrice == 0 ? 2000 : _basePrice;
    final shotExtra = _shotOption.contains('+500') ? 500 : 0;
    final syrupExtra =
        _syrupOptions.where((item) => item.contains('+500')).length * 500;
    return (base + _sizeExtra + shotExtra + syrupExtra) * _quantity;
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
    buffer.write('원');
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final progressValue = (widget.stepIndex + 1) / widget.totalSteps;
    final isPlaceStep = widget.stepIndex == 0;
    final isOptionStep = widget.stepIndex == 2;
    final isConfirmStep = widget.stepIndex == widget.totalSteps - 2;
    final isPaymentStep = widget.stepIndex == widget.totalSteps - 1;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Container(
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _MegaColors.surface,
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
                    _buildMegaHeader(),
                    _buildCategoryTabBar(),
                    LinearProgressIndicator(
                      value: progressValue,
                      minHeight: 6,
                      backgroundColor: const Color(0xFFE0E0E0),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(_MegaColors.black),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildMissionBanner(),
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
                            if (isOptionStep) ...[
                              _buildOptionPanel(),
                              const SizedBox(height: 16),
                            ],
                            if (isConfirmStep) ...[
                              _buildOrderReceipt(),
                              const SizedBox(height: 16),
                            ],
                            if (isPaymentStep) ...[
                              _buildPaymentTerminal(),
                              const SizedBox(height: 16),
                            ],
                            _buildMenuGrid(isPlaceStep: isPlaceStep),
                          ],
                        ),
                      ),
                    ),
                    _buildBottomCartBar(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMegaHeader() {
    final mins = widget.remainingSeconds ~/ 60;
    final secs = (widget.remainingSeconds % 60).toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: _MegaColors.yellow,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _MegaColors.black,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'MEGA',
              style: TextStyle(
                color: _MegaColors.yellow,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MEGA MGC 스텝 커피',
                  style: TextStyle(
                    color: _MegaColors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '${widget.step.stepOrder}/${widget.totalSteps}단계 · 대용량 카페 주문 연습',
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: widget.isTimeWarning
                  ? _MegaColors.hotRed
                  : _MegaColors.black,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, color: _MegaColors.yellow, size: 16),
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
                  ? _MegaColors.hotRed
                  : _MegaColors.darkYellow,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '실수 ${widget.totalMistakes}',
              style: TextStyle(
                color:
                    widget.totalMistakes > 0 ? Colors.white : _MegaColors.black,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabBar() {
    return Container(
      color: _MegaColors.black,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: _tabs.asMap().entries.map((entry) {
          final idx = entry.key;
          final label = entry.value;
          final active = idx == widget.stepIndex;
          final done = idx < widget.stepIndex;
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: active
                    ? _MegaColors.yellow
                    : (done ? const Color(0xFF3A3A3A) : Colors.transparent),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                done ? '✓ $label' : label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w900 : FontWeight.w600,
                  color: active
                      ? _MegaColors.black
                      : (done ? _MegaColors.yellow : Colors.white70),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMissionBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _MegaColors.black, width: 2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _MegaColors.yellow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '안내',
              style: TextStyle(
                color: _MegaColors.black,
                fontSize: 14,
                fontWeight: FontWeight.w900,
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
                color: _MegaColors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionPanel() {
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
                '음료 세부 옵션 (자유롭게 선택)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: _quantity > 1
                        ? () => setState(() => _quantity -= 1)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text(
                    '$_quantity잔',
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
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 16),
          const Text('에스프레소 샷',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _shots.map((shot) {
              return ChoiceChip(
                label: Text(shot),
                selected: _shotOption == shot,
                selectedColor: _MegaColors.yellow,
                onSelected: (_) => setState(() => _shotOption = shot),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          const Text('얼음량',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: _ices.map((ice) {
              return ChoiceChip(
                label: Text(ice),
                selected: _iceOption == ice,
                selectedColor: const Color(0xFFDCEBFF),
                onSelected: (_) => setState(() => _iceOption = ice),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          const Text('시럽 / 우유 변경',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _extras.map((extra) {
              final selected = _syrupOptions.contains(extra);
              return FilterChip(
                label: Text(extra),
                selected: selected,
                selectedColor: const Color(0xFFFFF3C4),
                onSelected: (checked) {
                  setState(() {
                    if (checked) {
                      _syrupOptions.add(extra);
                    } else {
                      _syrupOptions.remove(extra);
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

  Widget _buildOrderReceipt() {
    final syrupText =
        _syrupOptions.isEmpty ? '추가 옵션 없음' : _syrupOptions.join(', ');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: const Border(
          top: BorderSide(color: _MegaColors.yellow, width: 6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.receipt_long, color: _MegaColors.black),
              SizedBox(width: 8),
              Text(
                '주문 내역 확인',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const Divider(height: 18),
          _receiptRow('진행 내역', widget.selectedHistory.join(' → ')),
          _receiptRow('수량', '$_quantity잔'),
          _receiptRow('샷 옵션', _shotOption),
          _receiptRow('얼음량', _iceOption),
          _receiptRow('추가 옵션', syrupText),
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
                  color: _MegaColors.hotRed,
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
        color: _MegaColors.black,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.credit_card, color: _MegaColors.yellow, size: 38),
              SizedBox(width: 12),
              Icon(Icons.qr_code_scanner, color: Colors.white, size: 34),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '결제 금액 ${_formatWon(_totalPrice)} (모의 결제)',
            style: const TextStyle(
              color: _MegaColors.yellow,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '아래 카드 투입구에 카드를 꽂아주세요 (실제 결제되지 않음)',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          const Icon(Icons.arrow_downward, color: _MegaColors.yellow, size: 30),
          Container(
            width: 180,
            height: 10,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _MegaColors.yellow, width: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGrid({required bool isPlaceStep}) {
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
            final meta = MegaMenuMeta.resolve(option.key);
            final isCancel = option.key == 'cancel_order';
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
                      vertical: isPlaceStep ? 26 : 16,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isCancel ? Colors.black26 : _MegaColors.yellow,
                        width: 2.5,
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
                              color: meta.tagColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              meta.tag,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: isPlaceStep ? 84 : 64,
                          height: isPlaceStep ? 84 : 64,
                          decoration: BoxDecoration(
                            color: isCancel
                                ? const Color(0xFFEEEEEE)
                                : const Color(0xFFFFF8D6),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            meta.icon,
                            size: isPlaceStep ? 46 : 36,
                            color: isCancel
                                ? Colors.black54
                                : _MegaColors.black,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          option.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isPlaceStep ? 21 : 18,
                            fontWeight: FontWeight.w900,
                            color: _MegaColors.black,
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
                        if (meta.price > 0) ...[
                          const SizedBox(height: 8),
                          Text(
                            _formatWon(meta.price),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: _MegaColors.hotRed,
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

  Widget _buildBottomCartBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: _MegaColors.darkBar,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _MegaColors.yellow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$_quantity',
              style: const TextStyle(
                color: _MegaColors.black,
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
                    color: _MegaColors.yellow,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  widget.selectedHistory.isEmpty
                      ? '매장/포장과 메뉴를 선택해 주세요'
                      : '${widget.selectedHistory.join(' · ')} | $_shotOption · $_iceOption',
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
