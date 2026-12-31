import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../models/session_models.dart';
import '../services/kiosk_api_service.dart';
import '../utils/korean_labels.dart';
import '../widgets/senior_widgets.dart';

class HistoryDetailScreen extends StatefulWidget {
  final KioskApiService apiService;
  final int sessionId;

  const HistoryDetailScreen({
    super.key,
    required this.apiService,
    required this.sessionId,
  });

  @override
  State<HistoryDetailScreen> createState() => _HistoryDetailScreenState();
}

class _HistoryDetailScreenState extends State<HistoryDetailScreen> {
  bool _loading = true;
  String? _errorMessage;
  SessionDetail? _detail;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final result = await widget.apiService.fetchSessionDetail(widget.sessionId);
      if (!mounted) return;
      setState(() {
        _detail = result;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '연습 상세 기록',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return ErrorStateView(
        message: _errorMessage!,
        onRetry: _loadDetail,
      );
    }
    final detail = _detail!;
    final s = detail.session;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.scenarioTitle,
                  style: const TextStyle(
                    fontSize: AppConfig.titleFontSize,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '상태: ${KoreanLabels.sessionStatus(s.sessionStatus)} · 결과: ${KoreanLabels.resultGrade(s.resultGrade)}',
                  style: const TextStyle(fontSize: AppConfig.bodyFontSize),
                ),
                const SizedBox(height: 4),
                Text(
                  '총 오터치: ${s.totalMistakeCount}회 · 총 소요 시간: ${(s.totalDurationMs / 1000).toStringAsFixed(1)}초',
                  style: const TextStyle(fontSize: AppConfig.bodyFontSize),
                ),
              ],
            ),
          ),
        ),
        if (detail.weakestStep != null) ...[
          const SizedBox(height: 16),
          MistakeFeedbackBanner(
            message: '취약 단계: ${detail.weakestStep!.reason}',
            showHint: true,
          ),
        ],
        const SizedBox(height: 20),
        const Text(
          '단계별 터치 기록',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        if (detail.attempts.isEmpty)
          const Text(
            '기록된 터치 이벤트가 없습니다.',
            style: TextStyle(fontSize: AppConfig.bodyFontSize),
          )
        else
          ...detail.attempts.map(
            (attempt) => Card(
              child: ListTile(
                leading: Icon(
                  attempt.isCorrect ? Icons.check_circle : Icons.cancel,
                  color: attempt.isCorrect ? Colors.green : Colors.redAccent,
                ),
                title: Text(
                  '${attempt.stepOrder}단계 · ${KoreanLabels.targetKey(attempt.tappedTargetKey)}',
                  style: const TextStyle(
                    fontSize: AppConfig.bodyFontSize,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  '체류 시간: ${(attempt.dwellTimeMs / 1000).toStringAsFixed(1)}초',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
