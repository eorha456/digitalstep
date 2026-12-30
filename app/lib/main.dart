import 'package:flutter/material.dart';
import 'screens/scenario_list_screen.dart';
import 'services/kiosk_api_service.dart';

void main() {
  final apiService = KioskApiService();
  runApp(DigitalStepApp(apiService: apiService));
}

class DigitalStepApp extends StatelessWidget {
  final KioskApiService apiService;

  const DigitalStepApp({
    super.key,
    required this.apiService,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '시니어 키오스크 연습 앱',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E5AA8)),
        useMaterial3: true,
      ),
      home: ScenarioListScreen(apiService: apiService),
    );
  }
}
