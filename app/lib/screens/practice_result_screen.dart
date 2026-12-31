import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../models/session_models.dart';
import '../utils/korean_labels.dart';
import '../widgets/senior_widgets.dart';

class PracticeResultScreen extends StatelessWidget {
  final String scenarioTitle;
  final CompleteSessionResult result;

  const PracticeResultScreen({
    super.key,
    required this.scenarioTitle,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final passed = result.resultGrade == 'PASSED';
    final totalSeconds = (result.totalDurationMs / 1000).toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '연습 결과',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        passed ? Icons.check_circle : Icons.refresh,
                        size: 64,
                        color: passed ? Colors.green : Colors.orange,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        passed ? '연습 통과!' : '다시 도전해 보세요',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        scenarioTitle,
                        style: const TextStyle(
                          fontSize: AppConfig.bodyFontSize,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        result.message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: AppConfig.bodyFontSize,
                          height: 1.4,
                        ),
                      ),
                      const Divider(height: 32),
                      _MetricRow(
                        label: '종료 상태',
                        value: KoreanLabels.sessionStatus(result.sessionStatus),
                      ),
                      const SizedBox(height: 8),
                      _MetricRow(
                        label: '총 오터치 횟수',
                        value: '${result.totalMistakeCount}회',
                      ),
                      const SizedBox(height: 8),
                      _MetricRow(
                        label: '총 소요 시간',
                        value: '$totalSeconds초',
                      ),
                    ],
                  ),
                ),
              ),
              if (result.weakestStep != null) ...[
                const SizedBox(height: 16),
                MistakeFeedbackBanner(
                  message:
                      '집중 연습 추천: ${result.weakestStep!.reason} (${(result.weakestStep!.totalDwellTimeMs / 1000).toStringAsFixed(1)}초 체류)',
                  showHint: true,
                ),
              ],
              const Spacer(),
              BigActionButton(
                label: '목록으로 돌아가기',
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetricRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: AppConfig.bodyFontSize)),
        Text(
          value,
          style: const TextStyle(
            fontSize: AppConfig.bodyFontSize,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
