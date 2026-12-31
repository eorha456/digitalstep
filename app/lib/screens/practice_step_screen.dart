import 'dart:async';
import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../config/app_theme.dart';
import '../models/scenario_models.dart';
import '../services/kiosk_api_service.dart';
import '../widgets/senior_widgets.dart';
import 'practice_result_screen.dart';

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

    final step = widget.steps[_currentIndex];
    final totalSteps = widget.steps.length;
    final progressValue = (_currentIndex + 1) / totalSteps;
    final progressPercent = (progressValue * 100).round();
    final remaining =
        (widget.scenario.timeLimitSeconds - _elapsedSeconds).clamp(0, 9999);
    final isTimeWarning = remaining <= _timeWarningThresholdSeconds;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.scenario.title} (${step.stepOrder}/$totalSteps)',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(
            onPressed: _submitting
                ? null
                : () => _finishSession(requestedStatus: 'ABORTED'),
            child: const Text(
              '그만하기',
              style: TextStyle(fontSize: 16, color: Colors.white),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '진행률: $progressPercent% (${_currentIndex + 1}/$totalSteps단계)',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                  Text(
                    '오터치: $_totalMistakes회',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.mistakeBorder,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progressValue,
                  minHeight: 12,
                  backgroundColor: const Color(0xFFDCE5F2),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 22,
                    color:
                        isTimeWarning ? AppTheme.mistakeBorder : Colors.black87,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '남은 시간: ${remaining ~/ 60}분 ${remaining % 60}초',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: isTimeWarning
                          ? AppTheme.mistakeBorder
                          : Colors.black87,
                    ),
                  ),
                ],
              ),
              if (isTimeWarning) ...[
                const SizedBox(height: 10),
                const MistakeFeedbackBanner(
                  message: '시간이 1분 이내로 남았습니다. 천천히 마무리해 주세요.',
                  showHint: false,
                ),
              ],
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceTint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  step.instructionText,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_feedbackMessage != null) ...[
                MistakeFeedbackBanner(
                  message: _feedbackMessage!,
                  showHint: _showHint,
                ),
                const SizedBox(height: 16),
              ],
              const Spacer(),
              ...step.options.map(
                (option) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: BigActionButton(
                    label: option.label,
                    onPressed:
                        _submitting ? null : () => _onOptionTapped(option),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
