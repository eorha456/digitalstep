import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../models/session_models.dart';
import '../services/kiosk_api_service.dart';
import '../widgets/senior_widgets.dart';
import 'history_detail_screen.dart';

class PracticeHistoryScreen extends StatefulWidget {
  final KioskApiService apiService;

  const PracticeHistoryScreen({
    super.key,
    required this.apiService,
  });

  @override
  State<PracticeHistoryScreen> createState() => _PracticeHistoryScreenState();
}

class _PracticeHistoryScreenState extends State<PracticeHistoryScreen> {
  bool _loading = true;
  String? _errorMessage;
  PagedSessions? _paged;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final result = await widget.apiService.fetchSessions(page: 0, size: 10);
      if (!mounted) return;
      setState(() {
        _paged = result;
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
          '연습 이력 (최근 10건)',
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
        onRetry: _loadHistory,
      );
    }
    final items = _paged?.items ?? const [];
    if (items.isEmpty) {
      return const Center(
        child: Text(
          '아직 연습 이력이 없습니다.',
          style: TextStyle(fontSize: AppConfig.bodyFontSize),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        final seconds = (item.totalDurationMs / 1000).toStringAsFixed(1);
        final gradeLabel = item.resultGrade == 'PASSED'
            ? '통과'
            : item.resultGrade == 'RETRY_RECOMMENDED'
                ? '재도전 권장'
                : '진행 중';

        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            title: Text(
              '${item.scenarioTitle} · $gradeLabel',
              style: const TextStyle(
                fontSize: AppConfig.bodyFontSize,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '오터치 ${item.totalMistakeCount}회 · $seconds초 · ${item.sessionStatus}',
                style: const TextStyle(fontSize: 16),
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => HistoryDetailScreen(
                    apiService: widget.apiService,
                    sessionId: item.sessionId,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
