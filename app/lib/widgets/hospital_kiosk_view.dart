import 'package:flutter/material.dart';
import '../models/scenario_models.dart';
import '../widgets/senior_widgets.dart';

/// 대학병원 무인 접수·수납 키오스크 컬러 시스템 (추가 패키지 없이 기본 Flutter SDK만 사용)
class _HospitalColors {
  static const Color teal = Color(0xFF00796B);
  static const Color darkTeal = Color(0xFF004D40);
  static const Color softMint = Color(0xFFEFF7F6);
  static const Color infoBlue = Color(0xFF1565C0);
  static const Color surface = Color(0xFFF3F7F7);
  static const Color alertRed = Color(0xFFC62828);
}

class HospitalMenuMeta {
  final String badge;
  final Color badgeColor;
  final String detail;
  final String? extra;
  final IconData icon;

  const HospitalMenuMeta({
    required this.badge,
    required this.badgeColor,
    required this.detail,
    this.extra,
    required this.icon,
  });

  static HospitalMenuMeta resolve(String key) {
    switch (key) {
      case 'first_visit':
        return const HospitalMenuMeta(
          badge: '초진',
          badgeColor: _HospitalColors.teal,
          detail: '이 병원에 처음 오신 분',
          extra: '접수증 작성 연습',
          icon: Icons.person_add_alt_1,
        );
      case 'revisit':
        return const HospitalMenuMeta(
          badge: '재진',
          badgeColor: _HospitalColors.infoBlue,
          detail: '이전에 진료 기록이 있는 분',
          extra: '예약 확인 연습',
          icon: Icons.person_outline,
        );
      case 'dept_internal':
        return const HospitalMenuMeta(
          badge: '본관 2층',
          badgeColor: _HospitalColors.teal,
          detail: '감기 · 소화 · 고혈압 · 당뇨',
          extra: '예상 대기 약 15분',
          icon: Icons.medical_services,
        );
      case 'dept_ortho':
        return const HospitalMenuMeta(
          badge: '본관 3층',
          badgeColor: _HospitalColors.infoBlue,
          detail: '허리 · 무릎 · 관절 · 통증',
          extra: '예상 대기 약 25분',
          icon: Icons.accessibility_new,
        );
      case 'dept_ent':
        return const HospitalMenuMeta(
          badge: '본관 2층',
          badgeColor: Color(0xFF546E7A),
          detail: '귀 · 코 · 목 · 어지럼증',
          extra: '예상 대기 약 10분',
          icon: Icons.healing,
        );
      case 'verify_name_mock':
        return const HospitalMenuMeta(
          badge: '모의 확인',
          badgeColor: _HospitalColors.teal,
          detail: '이름으로 간편 확인 (연습용)',
          extra: '개인정보 입력 없음',
          icon: Icons.badge_outlined,
        );
      case 'verify_card_mock':
        return const HospitalMenuMeta(
          badge: '모의 스캔',
          badgeColor: _HospitalColors.infoBlue,
          detail: '신분증/건강보험증 스캔 연습',
          extra: '실제 스캔 없음',
          icon: Icons.document_scanner_outlined,
        );
      case 'confirm_checkin':
        return const HospitalMenuMeta(
          badge: '접수 확정',
          badgeColor: _HospitalColors.teal,
          detail: '선택한 진료과로 접수 진행',
          extra: '다음 단계 이동',
          icon: Icons.check_circle,
        );
      case 'cancel_checkin':
        return const HospitalMenuMeta(
          badge: '취소',
          badgeColor: Colors.black45,
          detail: '입력 내용을 지우고 처음으로',
          icon: Icons.restart_alt,
        );
      case 'print_ticket_mock':
        return const HospitalMenuMeta(
          badge: '발권',
          badgeColor: _HospitalColors.teal,
          detail: '대기번호표 출력 (연습용 모의)',
          extra: '연습 완료 단계',
          icon: Icons.print,
        );
      case 'skip_ticket_mock':
        return const HospitalMenuMeta(
          badge: '건너뛰기',
          badgeColor: Colors.black45,
          detail: '종이 번호표 없이 확인',
          icon: Icons.schedule,
        );
      default:
        return const HospitalMenuMeta(
          badge: '선택',
          badgeColor: _HospitalColors.teal,
          detail: '원하는 항목을 눌러주세요',
          icon: Icons.touch_app,
        );
    }
  }
}

class HospitalKioskView extends StatefulWidget {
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

  const HospitalKioskView({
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
  State<HospitalKioskView> createState() => _HospitalKioskViewState();
}

class _HospitalKioskViewState extends State<HospitalKioskView> {
  String _visitPurpose = '일반 진료';
  final Set<String> _symptoms = {'감기·기침'};

  static const List<String> _stepLabels = [
    '방문유형',
    '진료과',
    '본인확인',
    '접수확인',
    '번호표',
  ];
  static const List<String> _purposes = ['일반 진료', '건강검진', '처방전 재발급'];
  static const List<String> _symptomOptions = [
    '감기·기침',
    '소화불량',
    '허리·관절',
    '두통·어지럼',
  ];

  @override
  Widget build(BuildContext context) {
    final progressValue = (widget.stepIndex + 1) / widget.totalSteps;
    final isFirstStep = widget.stepIndex == 0;
    final isVerifyStep = widget.stepIndex == 2;
    final isConfirmStep = widget.stepIndex == widget.totalSteps - 2;
    final isTicketStep = widget.stepIndex == widget.totalSteps - 1;

    return Scaffold(
      backgroundColor: const Color(0xFF1F2D2E),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Container(
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _HospitalColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFF102022), width: 6),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black45,
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  children: [
                    _buildHeader(),
                    _buildStepperBar(),
                    LinearProgressIndicator(
                      value: progressValue,
                      minHeight: 6,
                      backgroundColor: const Color(0xFFD5E3E1),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        _HospitalColors.teal,
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildNoticeBanner(),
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
                            if (isVerifyStep) ...[
                              _buildMockCheckinPanel(),
                              const SizedBox(height: 16),
                            ],
                            if (isConfirmStep) ...[
                              _buildCheckinSummaryCard(),
                              const SizedBox(height: 16),
                            ],
                            if (isTicketStep) ...[
                              _buildTicketPrinterGraphic(),
                              const SizedBox(height: 16),
                            ],
                            _buildCardsGrid(isFirstStep: isFirstStep),
                          ],
                        ),
                      ),
                    ),
                    _buildBottomBar(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final mins = widget.remainingSeconds ~/ 60;
    final secs = (widget.remainingSeconds % 60).toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: _HospitalColors.teal,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.local_hospital,
              color: _HospitalColors.teal,
              size: 30,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '디지털스텝 종합병원',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '무인 진료 접수 · 번호표 발권기 (${widget.step.stepOrder}/${widget.totalSteps}단계)',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: widget.isTimeWarning
                  ? _HospitalColors.alertRed
                  : _HospitalColors.darkTeal,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, color: Colors.white, size: 16),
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
                  ? const Color(0xFFD99A00)
                  : _HospitalColors.darkTeal,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '실수 ${widget.totalMistakes}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepperBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: _stepLabels.asMap().entries.map((entry) {
          final idx = entry.key;
          final label = entry.value;
          final active = idx == widget.stepIndex;
          final done = idx < widget.stepIndex;
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: active
                    ? _HospitalColors.teal
                    : (done ? _HospitalColors.softMint : const Color(0xFFF0F2F2)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                done ? '✓ $label' : '${idx + 1}.$label',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: active ? FontWeight.w900 : FontWeight.w600,
                  color: active
                      ? Colors.white
                      : (done ? _HospitalColors.teal : Colors.black54),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNoticeBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _HospitalColors.teal, width: 2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _HospitalColors.infoBlue,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '접수 안내',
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

  Widget _buildMockCheckinPanel() {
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
          const Row(
            children: [
              Icon(Icons.security, color: _HospitalColors.teal, size: 20),
              SizedBox(width: 6),
              Text(
                '연습용 화면 — 실제 개인정보는 입력하지 않습니다.',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _HospitalColors.teal,
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          const Text('방문 목적 (선택)',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _purposes.map((purpose) {
              return ChoiceChip(
                label: Text(purpose),
                selected: _visitPurpose == purpose,
                selectedColor: _HospitalColors.softMint,
                onSelected: (_) => setState(() => _visitPurpose = purpose),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          const Text('불편한 증상 (선택)',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _symptomOptions.map((symptom) {
              final selected = _symptoms.contains(symptom);
              return FilterChip(
                label: Text(symptom),
                selected: selected,
                selectedColor: const Color(0xFFDCEBFF),
                onSelected: (checked) {
                  setState(() {
                    if (checked) {
                      _symptoms.add(symptom);
                    } else {
                      _symptoms.remove(symptom);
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

  Widget _buildCheckinSummaryCard() {
    final symptomText =
        _symptoms.isEmpty ? '선택 없음' : _symptoms.join(', ');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: const Border(
          top: BorderSide(color: _HospitalColors.teal, width: 6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.assignment_turned_in, color: _HospitalColors.teal),
              SizedBox(width: 8),
              Text(
                '진료 접수 내역 확인',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const Divider(height: 18),
          _row('선택 내역', widget.selectedHistory.join(' → ')),
          _row('방문 목적', _visitPurpose),
          _row('불편 증상', symptomText),
          _row('접수 창구', '본관 2층 무인 접수대 (예시)'),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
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

  Widget _buildTicketPrinterGraphic() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _HospitalColors.darkTeal,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            '대기번호표 발권기 (연습용 모의)',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              children: [
                Text(
                  '대기번호',
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                ),
                Text(
                  'A - 024',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: _HospitalColors.teal,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  '예상 대기 인원: 12명',
                  style: TextStyle(fontSize: 14, color: Colors.black87),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Icon(Icons.arrow_downward, color: Colors.white, size: 28),
          const Text(
            '아래 버튼을 눌러 접수표 발권을 완료해 주세요',
            style: TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildCardsGrid({required bool isFirstStep}) {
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
            final meta = HospitalMenuMeta.resolve(option.key);
            final isCancel = option.key == 'cancel_checkin';
            return SizedBox(
              width: cardWidth,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                elevation: 3,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: widget.submitting
                      ? null
                      : () => widget.onOptionTapped(option),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: isFirstStep ? 26 : 16,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isCancel
                            ? Colors.black26
                            : _HospitalColors.teal.withValues(alpha: 0.35),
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
                              color: meta.badgeColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              meta.badge,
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
                          width: isFirstStep ? 84 : 64,
                          height: isFirstStep ? 84 : 64,
                          decoration: BoxDecoration(
                            color: isCancel
                                ? const Color(0xFFEEEEEE)
                                : _HospitalColors.softMint,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            meta.icon,
                            size: isFirstStep ? 46 : 36,
                            color: isCancel
                                ? Colors.black54
                                : _HospitalColors.teal,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          option.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isFirstStep ? 21 : 18,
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
                        if (meta.extra != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            meta.extra!,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: _HospitalColors.infoBlue,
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

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: _HospitalColors.darkTeal,
      child: Row(
        children: [
          const Icon(Icons.support_agent, color: Colors.white, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.selectedHistory.isEmpty
                      ? '방문 유형과 진료과를 선택해 주세요'
                      : widget.selectedHistory.join('  →  '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Text(
                  '진료 시간: 평일 09:00 ~ 17:30 · 연습용 무인 접수기',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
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
