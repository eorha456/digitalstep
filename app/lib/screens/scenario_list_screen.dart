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
  static const Color _primaryInk = Color(0xFF111827);
  static const Color _secondaryInk = Color(0xFF1F2937);
  static const Color _accentNavy = Color(0xFF123B73);
  static const Color _guideSurface = Color(0xFFEEF4FF);
  static const Color _guideBorder = Color(0xFF93B4E8);
  static const Color _cardBorder = Color(0xFFC5D5EA);
  static const Color _metaSurface = Color(0xFFF4F7FB);
  static const Color _metaBorder = Color(0xFFD6E0EE);

  bool _loading = true;
  String? _errorMessage;
  List<Scenario> _scenarios = const [];
  int? _startingScenarioId;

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
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = '연습 목록을 불러오는 중 문제가 발생했습니다. 잠시 후 다시 시도해 주세요.';
        _loading = false;
      });
    }
  }

  Future<void> _startScenario(Scenario scenario) async {
    if (_startingScenarioId != null) return;
    setState(() => _startingScenarioId = scenario.id);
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
      _showErrorSnackBar(e.message);
    } catch (_) {
      if (!mounted) return;
      _showErrorSnackBar('연습을 시작하는 중 문제가 발생했습니다. 다시 시도해 주세요.');
    } finally {
      if (mounted) {
        setState(() => _startingScenarioId = null);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _primaryInk,
        content: Text(
          message,
          style: const TextStyle(
            fontSize: AppConfig.bodyFontSize,
            color: Colors.white,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  String _formatTimeLimit(int seconds) {
    if (seconds <= 0) {
      return '0초';
    }
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (minutes > 0 && remainingSeconds == 0) {
      return '$minutes분';
    }
    if (minutes > 0) {
      return '$minutes분 $remainingSeconds초';
    }
    return '$remainingSeconds초';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '키오스크 연습하기',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: _primaryInk,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Semantics(
              button: true,
              label: '연습 이력 화면으로 이동',
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          PracticeHistoryScreen(apiService: widget.apiService),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  foregroundColor: _accentNavy,
                  side: const BorderSide(color: _guideBorder, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.history, size: 22),
                label: const Text(
                  '연습 이력',
                  style: TextStyle(
                    fontSize: AppConfig.bodyFontSize,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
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
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(strokeWidth: 4),
              SizedBox(height: 18),
              Text(
                '연습 목록을 불러오고 있습니다...',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppConfig.bodyFontSize,
                  fontWeight: FontWeight.w600,
                  color: _primaryInk,
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (_errorMessage != null) {
      return ErrorStateView(
        message: _errorMessage!,
        onRetry: _loadScenarios,
      );
    }
    if (_scenarios.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _loadScenarios,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        itemCount: _scenarios.length + 1,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildGuideBanner();
          }
          final scenario = _scenarios[index - 1];
          return _buildScenarioCard(scenario);
        },
      ),
    );
  }

  Widget _buildGuideBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _guideSurface,
        border: Border.all(color: _guideBorder, width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.touch_app, color: _accentNavy, size: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '이용 가능한 연습 ${_scenarios.length}개',
                  style: const TextStyle(
                    fontSize: AppConfig.bodyFontSize,
                    fontWeight: FontWeight.w800,
                    color: _accentNavy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            '원하는 연습을 골라 아래 큰 버튼을 눌러 천천히 시작해 보세요.',
            style: TextStyle(
              fontSize: AppConfig.bodyFontSize,
              color: _secondaryInk,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      onRefresh: _loadScenarios,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: _metaSurface,
                      border: Border.all(color: _cardBorder, width: 1.5),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.inbox_outlined,
                          size: 60,
                          color: _accentNavy,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          '현재 이용 가능한 연습이 없습니다.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: _primaryInk,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          '잠시 후 아래 버튼을 눌러 연습 목록을 다시 확인해 주세요.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppConfig.bodyFontSize,
                            color: _secondaryInk,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),
                        BigActionButton(
                          label: '목록 다시 불러오기',
                          onPressed: _loadScenarios,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildScenarioCard(Scenario scenario) {
    final isStartingAny = _startingScenarioId != null;
    final isStartingThis = _startingScenarioId == scenario.id;

    return Card(
      elevation: 2,
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: _cardBorder, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _accentNavy,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '연습 ${scenario.displayOrder}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              scenario.title,
              style: const TextStyle(
                fontSize: AppConfig.titleFontSize,
                fontWeight: FontWeight.w800,
                color: _primaryInk,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              scenario.description,
              style: const TextStyle(
                fontSize: AppConfig.bodyFontSize,
                color: _secondaryInk,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _metaSurface,
                border: Border.all(color: _metaBorder),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ScenarioMetaRow(
                    icon: Icons.timer_outlined,
                    text: '제한 시간: ${_formatTimeLimit(scenario.timeLimitSeconds)}',
                  ),
                  const SizedBox(height: 8),
                  _ScenarioMetaRow(
                    icon: Icons.check_circle_outline,
                    text: '통과 기준: 오터치 ${scenario.maxMistakesForPass}회 이하',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Semantics(
              button: true,
              label: '${scenario.title} 연습 시작하기',
              child: BigActionButton(
                label: isStartingThis ? '연습 준비 중...' : '연습 시작하기',
                onPressed:
                    isStartingAny ? null : () => _startScenario(scenario),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScenarioMetaRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ScenarioMetaRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: const Color(0xFF123B73)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: AppConfig.bodyFontSize,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
