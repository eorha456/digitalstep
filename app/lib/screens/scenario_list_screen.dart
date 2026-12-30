import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../models/scenario_models.dart';
import '../services/kiosk_api_service.dart';
import '../widgets/senior_widgets.dart';
import 'practice_history_screen.dart';
import 'practice_step_screen.dart';

class ScenarioListScreen extends StatefulWidget {
  final KioskApiService apiService;

  const ScenarioListScreen({
    super.key,
    required this.apiService,
  });

  @override
  State<ScenarioListScreen> createState() => _ScenarioListScreenState();
}

class _ScenarioListScreenState extends State<ScenarioListScreen> {
  bool _loading = true;
  String? _errorMessage;
  List<Scenario> _scenarios = const [];
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _loadScenarios();
  }

  Future<void> _loadScenarios() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final list = await widget.apiService.fetchScenarios();
      if (!mounted) return;
      setState(() {
        _scenarios = list;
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

  Future<void> _startScenario(Scenario scenario) async {
    if (_starting) return;
    setState(() => _starting = true);
    try {
      final steps = await widget.apiService.fetchScenarioSteps(scenario.id);
      final session = await widget.apiService.createSession(scenario.id);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PracticeStepScreen(
            apiService: widget.apiService,
            scenario: scenario,
            steps: steps,
            sessionId: session.sessionId,
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _starting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '키오스크 연습하기',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      PracticeHistoryScreen(apiService: widget.apiService),
                ),
              );
            },
            icon: const Icon(Icons.history),
            label: const Text('연습 이력', style: TextStyle(fontSize: 16)),
          ),
        ],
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
        onRetry: _loadScenarios,
      );
    }
    if (_scenarios.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            '현재 이용 가능한 연습이 없습니다.',
            style: TextStyle(fontSize: AppConfig.bodyFontSize),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: _scenarios.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final scenario = _scenarios[index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scenario.title,
                  style: const TextStyle(
                    fontSize: AppConfig.titleFontSize,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  scenario.description,
                  style: const TextStyle(
                    fontSize: AppConfig.bodyFontSize,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '제한 시간 ${scenario.timeLimitSeconds ~/ 60}분 · 통과 기준 오터치 ${scenario.maxMistakesForPass}회 이하',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 16),
                BigActionButton(
                  label: _starting ? '준비 중...' : '연습 시작하기',
                  onPressed: _starting ? null : () => _startScenario(scenario),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
