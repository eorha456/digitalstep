import 'dart:async';
import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../config/app_theme.dart';
import '../models/scenario_models.dart';
import '../services/kiosk_api_service.dart';
import '../widgets/fast_food_kiosk_view.dart';
import '../widgets/hospital_kiosk_view.dart';
import '../widgets/mega_coffee_kiosk_view.dart';
import '../widgets/senior_widgets.dart';
import 'practice_result_screen.dart';

class _KioskBrandStyle {
  final Color primary;
  final Color accent;
  final Color headerBg;
  final Color boardBg;
  final IconData brandIcon;
  final String brandName;
  final String subTitle;

  const _KioskBrandStyle({
    required this.primary,
    required this.accent,
    required this.headerBg,
    required this.boardBg,
    required this.brandIcon,
    required this.brandName,
    required this.subTitle,
  });

  static _KioskBrandStyle fromTitle(String title) {
    if (title.contains('병원')) {
      return const _KioskBrandStyle(
        primary: Color(0xFF00796B),
        accent: Color(0xFFE0F2F1),
        headerBg: Color(0xFF00695C),
        boardBg: Color(0xFFF3FAF9),
        brandIcon: Icons.local_hospital,
        brandName: '디지털스텝 병원',
        subTitle: '무인 진료 접수 키오스크',
      );
    }
    if (title.contains('패스트푸드') || title.contains('버거')) {
      return const _KioskBrandStyle(
        primary: Color(0xFFC62828),
        accent: Color(0xFFFFF3E0),
        headerBg: Color(0xFFB71C1C),
        boardBg: Color(0xFFFFF8F2),
        brandIcon: Icons.lunch_dining,
        brandName: '디지털스텝 버거',
        subTitle: '무인 주문 키오스크',
      );
    }
    return const _KioskBrandStyle(
      primary: Color(0xFF5D4037),
      accent: Color(0xFFF3E5D8),
      headerBg: Color(0xFF4E342E),
      boardBg: Color(0xFFFAF6F2),
      brandIcon: Icons.local_cafe,
      brandName: '디지털스텝 카페',
      subTitle: '무인 음료 주문 키오스크',
    );
  }
}

class _OptionVisual {
  final IconData icon;
  final String? priceOrTag;
  final String? subtitle;

  const _OptionVisual({
    required this.icon,
    this.priceOrTag,
    this.subtitle,
  });

  static _OptionVisual resolve(String key) {
    switch (key) {
      case 'dine_in':
        return const _OptionVisual(
          icon: Icons.storefront,
          priceOrTag: '매장',
          subtitle: '매장에서 드시고 가기',
        );
      case 'takeout':
        return const _OptionVisual(
          icon: Icons.takeout_dining,
          priceOrTag: '포장',
          subtitle: '일회용 컵으로 포장',
        );
      case 'americano_hot':
        return const _OptionVisual(
          icon: Icons.coffee,
          priceOrTag: '3,500원',
          subtitle: 'HOT · 기본 샷 2잔',
        );
      case 'americano_ice':
        return const _OptionVisual(
          icon: Icons.local_drink,
          priceOrTag: '3,500원',
          subtitle: 'ICE · 시원한 얼음',
        );
      case 'cafe_latte':
        return const _OptionVisual(
          icon: Icons.emoji_food_beverage,
          priceOrTag: '4,000원',
          subtitle: '부드러운 우유 라떼',
        );
      case 'size_small':
        return const _OptionVisual(
          icon: Icons.local_cafe_outlined,
          priceOrTag: '+0원',
          subtitle: '작은 컵 (S)',
        );
      case 'size_medium':
        return const _OptionVisual(
          icon: Icons.local_cafe,
          priceOrTag: '+500원',
          subtitle: '가장 인기 (M)',
        );
      case 'size_large':
        return const _OptionVisual(
          icon: Icons.free_breakfast,
          priceOrTag: '+1,000원',
          subtitle: '넉넉한 컵 (L)',
        );
      case 'confirm_order':
      case 'confirm_checkin':
      case 'order_now':
        return const _OptionVisual(
          icon: Icons.check_circle_outline,
          priceOrTag: '다음 단계',
          subtitle: '선택 내용 확인 완료',
        );
      case 'cancel_order':
      case 'cancel_checkin':
      case 'clear_cart':
        return const _OptionVisual(
          icon: Icons.restart_alt,
          priceOrTag: '취소',
          subtitle: '처음 화면으로',
        );
      case 'mock_card_pay':
      case 'mock_burger_pay':
        return const _OptionVisual(
          icon: Icons.credit_card,
          priceOrTag: '모의 결제',
          subtitle: '실제 결제되지 않음',
        );
      case 'mock_coupon_pay':
      case 'mock_point':
        return const _OptionVisual(
          icon: Icons.qr_code_2,
          priceOrTag: '모의',
          subtitle: '쿠폰/포인트 연습',
        );
      case 'first_visit':
        return const _OptionVisual(
          icon: Icons.person_add_alt_1,
          priceOrTag: '초진',
          subtitle: '처음 방문하신 분',
        );
      case 'revisit':
        return const _OptionVisual(
          icon: Icons.person_outline,
          priceOrTag: '재진',
          subtitle: '이전에 방문하신 분',
        );
      case 'dept_internal':
        return const _OptionVisual(
          icon: Icons.medical_services,
          priceOrTag: '진료과',
          subtitle: '감기 · 소화 · 만성질환',
        );
      case 'dept_ortho':
        return const _OptionVisual(
          icon: Icons.accessibility_new,
          priceOrTag: '진료과',
          subtitle: '관절 · 척추 · 통증',
        );
      case 'dept_ent':
        return const _OptionVisual(
          icon: Icons.healing,
          priceOrTag: '진료과',
          subtitle: '귀 · 코 · 목 진료',
        );
      case 'verify_name_mock':
        return const _OptionVisual(
          icon: Icons.badge_outlined,
          priceOrTag: '모의 확인',
          subtitle: '실제 정보 입력 없음',
        );
      case 'verify_card_mock':
        return const _OptionVisual(
          icon: Icons.document_scanner_outlined,
          priceOrTag: '모의 확인',
          subtitle: '신분증 스캔 연습',
        );
      case 'print_ticket_mock':
        return const _OptionVisual(
          icon: Icons.print,
          priceOrTag: '발권',
          subtitle: '대기 번호표 출력(모의)',
        );
      case 'skip_ticket_mock':
        return const _OptionVisual(
          icon: Icons.schedule,
          priceOrTag: '건너뛰기',
          subtitle: '나중에 확인하기',
        );
      case 'dine_in_burger':
        return const _OptionVisual(
          icon: Icons.restaurant,
          priceOrTag: '매장',
          subtitle: '트레이로 받기',
        );
      case 'takeout_burger':
        return const _OptionVisual(
          icon: Icons.shopping_bag,
          priceOrTag: '포장',
          subtitle: '종이봉투에 포장',
        );
      case 'bulgogi_burger':
        return const _OptionVisual(
          icon: Icons.lunch_dining,
          priceOrTag: '4,800원',
          subtitle: '달콤한 불고기 소스',
        );
      case 'cheese_burger':
        return const _OptionVisual(
          icon: Icons.fastfood,
          priceOrTag: '4,500원',
          subtitle: '고소한 체다 치즈',
        );
      case 'chicken_burger':
        return const _OptionVisual(
          icon: Icons.kebab_dining,
          priceOrTag: '5,000원',
          subtitle: '바삭한 치킨 패티',
        );
      case 'single_item':
        return const _OptionVisual(
          icon: Icons.lunch_dining_outlined,
          priceOrTag: '단품',
          subtitle: '버거만 선택',
        );
      case 'set_menu':
        return const _OptionVisual(
          icon: Icons.fastfood,
          priceOrTag: '세트',
          subtitle: '감자튀김 + 음료 포함',
        );
      default:
        return const _OptionVisual(
          icon: Icons.touch_app,
          subtitle: '버튼을 눌러 선택하세요',
        );
    }
  }
}

class PracticeStepScreen extends StatefulWidget {
  final KioskApiService apiService;
  final Scenario scenario;
  final List<KioskStepModel> steps;
  final int sessionId;

  const PracticeStepScreen({
    super.key,
    required this.apiService,
    required this.scenario,
    required this.steps,
    required this.sessionId,
  });

  @override
  State<PracticeStepScreen> createState() => _PracticeStepScreenState();
}

class _PracticeStepScreenState extends State<PracticeStepScreen> {
  static const int _timeWarningThresholdSeconds = 60;

  int _currentIndex = 0;
  int _totalMistakes = 0;
  int _elapsedSeconds = 0;
  bool _submitting = false;
  String? _feedbackMessage;
  bool _showHint = false;
  final List<String> _selectedHistory = [];
  late DateTime _stepEnteredAt;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _stepEnteredAt = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsedSeconds += 1);
      if (_elapsedSeconds >= widget.scenario.timeLimitSeconds && !_submitting) {
        _finishSession(requestedStatus: 'TIMEOUT');
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _onOptionTapped(StepOption option) async {
    if (_submitting) return;
    setState(() => _submitting = true);

    final currentStep = widget.steps[_currentIndex];
    final dwellMs = DateTime.now().difference(_stepEnteredAt).inMilliseconds;
    final safeDwellMs = dwellMs < 0 ? 0 : dwellMs;

    try {
      final result = await widget.apiService.recordAttempt(
        sessionId: widget.sessionId,
        stepOrder: currentStep.stepOrder,
        tappedTargetKey: option.key,
        dwellTimeMs: safeDwellMs,
      );

      if (!mounted) return;
      setState(() {
        _totalMistakes = result.totalMistakeCount;
        _feedbackMessage = result.feedbackMessage;
        _showHint = result.showHint;
      });

      if (result.isCorrect) {
        _selectedHistory.add(option.label);
        if (_currentIndex >= widget.steps.length - 1) {
          await _finishSession();
        } else {
          setState(() {
            _currentIndex += 1;
            _stepEnteredAt = DateTime.now();
            _feedbackMessage = null;
            _showHint = false;
          });
        }
      } else {
        setState(() {
          _stepEnteredAt = DateTime.now();
        });
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message, style: const TextStyle(fontSize: 16)),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _finishSession({String? requestedStatus}) async {
    _timer?.cancel();
    setState(() => _submitting = true);
    try {
      final result = await widget.apiService.completeSession(
        sessionId: widget.sessionId,
        requestedStatus: requestedStatus,
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PracticeResultScreen(
            scenarioTitle: widget.scenario.title,
            result: result,
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message, style: const TextStyle(fontSize: 16)),
        ),
      );
    }
  }

  void _showHintPreview(KioskStepModel step) {
    setState(() {
      _feedbackMessage = step.hintText;
      _showHint = true;
    });
  }

  Widget _withHintPreviewButton(Widget child, KioskStepModel step) {
    return Stack(
      children: [
        child,
        Positioned(
          right: 16,
          bottom: 92,
          child: FloatingActionButton.extended(
            heroTag: 'hint_preview_fab',
            onPressed: _submitting ? null : () => _showHintPreview(step),
            backgroundColor: const Color(0xFFB77900),
            foregroundColor: Colors.white,
            icon: const Icon(Icons.lightbulb_outline, size: 24),
            label: const Text(
              '힌트 미리 보기',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.steps.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.scenario.title)),
        body: const Center(
          child: Text(
            '등록된 연습 단계가 없습니다.',
            style: TextStyle(fontSize: AppConfig.bodyFontSize),
          ),
        ),
      );
    }

    final brand = _KioskBrandStyle.fromTitle(widget.scenario.title);
    final step = widget.steps[_currentIndex];
    final totalSteps = widget.steps.length;
    final progressValue = (_currentIndex + 1) / totalSteps;
    final progressPercent = (progressValue * 100).round();
    final remaining =
        (widget.scenario.timeLimitSeconds - _elapsedSeconds).clamp(0, 9999);
    final isTimeWarning = remaining <= _timeWarningThresholdSeconds;
    final isPaymentStep = _currentIndex == totalSteps - 1;
    final isConfirmStep = _currentIndex == totalSteps - 2;
    final isCafe = widget.scenario.title.contains('카페') ||
        widget.scenario.title.contains('커피');

    if (isCafe) {
      return _withHintPreviewButton(
        MegaCoffeeKioskView(
          scenario: widget.scenario,
          step: step,
          stepIndex: _currentIndex,
          totalSteps: totalSteps,
          remainingSeconds: remaining,
          isTimeWarning: isTimeWarning,
          totalMistakes: _totalMistakes,
          feedbackMessage: _feedbackMessage,
          showHint: _showHint,
          submitting: _submitting,
          selectedHistory: _selectedHistory,
          onOptionTapped: _onOptionTapped,
          onAbort: () => _finishSession(requestedStatus: 'ABORTED'),
        ),
        step,
      );
    }

    final isHospital = widget.scenario.title.contains('병원');

    if (isHospital) {
      return _withHintPreviewButton(
        HospitalKioskView(
          scenario: widget.scenario,
          step: step,
          stepIndex: _currentIndex,
          totalSteps: totalSteps,
          remainingSeconds: remaining,
          isTimeWarning: isTimeWarning,
          totalMistakes: _totalMistakes,
          feedbackMessage: _feedbackMessage,
          showHint: _showHint,
          submitting: _submitting,
          selectedHistory: _selectedHistory,
          onOptionTapped: _onOptionTapped,
          onAbort: () => _finishSession(requestedStatus: 'ABORTED'),
        ),
        step,
      );
    }

    final isFastFood = widget.scenario.title.contains('패스트푸드') ||
        widget.scenario.title.contains('버거');

    if (isFastFood) {
      return _withHintPreviewButton(
        FastFoodKioskView(
          scenario: widget.scenario,
          step: step,
          stepIndex: _currentIndex,
          totalSteps: totalSteps,
          remainingSeconds: remaining,
          isTimeWarning: isTimeWarning,
          totalMistakes: _totalMistakes,
          feedbackMessage: _feedbackMessage,
          showHint: _showHint,
          submitting: _submitting,
          selectedHistory: _selectedHistory,
          onOptionTapped: _onOptionTapped,
          onAbort: () => _finishSession(requestedStatus: 'ABORTED'),
        ),
        step,
      );
    }

    return _withHintPreviewButton(
      Scaffold(
        backgroundColor: const Color(0xFF2B313B),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Container(
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: brand.boardBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFF1A1E24), width: 6),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black45,
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildKioskHeader(
                        brand: brand,
                        stepOrder: step.stepOrder,
                        totalSteps: totalSteps,
                        progressPercent: progressPercent,
                        remaining: remaining,
                        isTimeWarning: isTimeWarning,
                      ),
                      LinearProgressIndicator(
                        value: progressValue,
                        minHeight: 8,
                        backgroundColor: Colors.black12,
                        valueColor: AlwaysStoppedAnimation<Color>(brand.primary),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildMissionBanner(brand, step.instructionText),
                              if (isTimeWarning) ...[
                                const SizedBox(height: 12),
                                const MistakeFeedbackBanner(
                                  message: '시간이 1분 이내로 남았습니다. 천천히 마무리해 주세요.',
                                  showHint: false,
                                ),
                              ],
                              if (_feedbackMessage != null) ...[
                                const SizedBox(height: 12),
                                MistakeFeedbackBanner(
                                  message: _feedbackMessage!,
                                  showHint: _showHint,
                                ),
                              ],
                              const SizedBox(height: 18),
                              if (isConfirmStep) ...[
                                _buildOrderSummaryReceipt(brand),
                                const SizedBox(height: 16),
                              ],
                              if (isPaymentStep) ...[
                                _buildCardTerminalGraphic(brand),
                                const SizedBox(height: 16),
                              ],
                              _buildOptionGrid(brand, step.options),
                            ],
                          ),
                        ),
                      ),
                      _buildBottomCartBar(brand),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      step,
    );
  }

  Widget _buildKioskHeader({
    required _KioskBrandStyle brand,
    required int stepOrder,
    required int totalSteps,
    required int progressPercent,
    required int remaining,
    required bool isTimeWarning,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      color: brand.headerBg,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(brand.brandIcon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  brand.brandName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${brand.subTitle} · $stepOrder/$totalSteps단계 ($progressPercent%)',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isTimeWarning ? AppTheme.mistakeBorder : Colors.white12,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${remaining ~/ 60}:${(remaining % 60).toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _totalMistakes > 0
                  ? const Color(0xFFD99A00)
                  : Colors.white12,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '실수 $_totalMistakes',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionBanner(_KioskBrandStyle brand, String instruction) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: brand.primary.withValues(alpha: 0.35), width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: brand.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '미션',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              instruction,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                height: 1.35,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummaryReceipt(_KioskBrandStyle brand) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long, color: brand.primary),
              const SizedBox(width: 8),
              const Text(
                '선택하신 내용 확인',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const Divider(height: 20),
          if (_selectedHistory.isEmpty)
            const Text('아직 선택한 항목이 없습니다.', style: TextStyle(fontSize: 16))
          else
            ..._selectedHistory.asMap().entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Text(
                          '${entry.key + 1}단계',
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppTheme.mutedText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          entry.value,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildCardTerminalGraphic(_KioskBrandStyle brand) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2937),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.credit_card, color: Colors.amberAccent, size: 46),
          const SizedBox(height: 8),
          const Text(
            '카드 결제 단말기 (연습용 모의 화면)',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            '실제 요금은 결제되지 않습니다. 아래 결제 버튼을 눌러주세요.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 12),
          Container(
            width: 180,
            height: 10,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: brand.accent.withValues(alpha: 0.7)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionGrid(_KioskBrandStyle brand, List<StepOption> options) {
    final crossAxisCount = options.length == 2 ? 2 : (options.length >= 3 ? 3 : 1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveColumns =
            constraints.maxWidth < 460 && crossAxisCount == 3
                ? 1
                : crossAxisCount;
        const spacing = 12.0;
        final cardWidth =
            (constraints.maxWidth - spacing * (effectiveColumns - 1)) /
                effectiveColumns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: options.map((option) {
            final visual = _OptionVisual.resolve(option.key);
            return SizedBox(
              width: cardWidth,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                elevation: 3,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: _submitting ? null : () => _onOptionTapped(option),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: brand.primary.withValues(alpha: 0.25),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: brand.accent,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            visual.icon,
                            color: brand.primary,
                            size: 38,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          option.label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: Colors.black87,
                          ),
                        ),
                        if (visual.subtitle != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            visual.subtitle!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppTheme.mutedText,
                            ),
                          ),
                        ],
                        if (visual.priceOrTag != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: brand.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              visual.priceOrTag!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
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

  Widget _buildBottomCartBar(_KioskBrandStyle brand) {
    final summary = _selectedHistory.isEmpty
        ? '선택한 항목이 여기에 표시됩니다'
        : _selectedHistory.join('  →  ');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black12, width: 1.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.shopping_basket_outlined, color: brand.primary, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: _submitting
                ? null
                : () => _finishSession(requestedStatus: 'ABORTED'),
            icon: const Icon(Icons.close, size: 18),
            label: const Text('그만하기', style: TextStyle(fontSize: 15)),
          ),
        ],
      ),
    );
  }
}
