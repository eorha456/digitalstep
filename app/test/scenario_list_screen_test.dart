import 'dart:convert';
import 'package:digitalstep_app/config/app_config.dart';
import 'package:digitalstep_app/screens/scenario_list_screen.dart';
import 'package:digitalstep_app/services/kiosk_api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  Widget buildTestApp(KioskApiService apiService) {
    return MaterialApp(
      home: ScenarioListScreen(apiService: apiService),
    );
  }

  testWidgets('REQ-001: 활성 시나리오 카드와 시니어 접근성 정보를 정상 표시한다',
      (WidgetTester tester) async {
    final client = MockClient((request) async {
      if (request.url.path == '/api/scenarios') {
        final payload = [
          {
            'id': 1,
            'title': '카페 주문 연습',
            'description': '매장 이용 선택부터 모의 결제까지 5단계로 연습합니다.',
            'displayOrder': 1,
            'timeLimitSeconds': 300,
            'maxMistakesForPass': 3,
          },
          {
            'id': 2,
            'title': '패스트푸드 주문 연습',
            'description': '메뉴 선택과 결제 과정을 천천히 연습합니다.',
            'displayOrder': 2,
            'timeLimitSeconds': 90,
            'maxMistakesForPass': 3,
          },
        ];
        return http.Response.bytes(
          utf8.encode(jsonEncode(payload)),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('Not Found', 404);
    });

    await tester.pumpWidget(buildTestApp(KioskApiService(client: client)));
    await tester.pumpAndSettle();

    expect(find.text('이용 가능한 연습 2개'), findsOneWidget);
    expect(find.text('연습 1'), findsOneWidget);
    expect(find.text('카페 주문 연습'), findsOneWidget);
    expect(find.text('제한 시간: 5분'), findsOneWidget);
    expect(find.text('제한 시간: 1분 30초'), findsOneWidget);
    expect(find.text('통과 기준: 오터치 3회 이하'), findsNWidgets(2));
    expect(find.text('연습 시작하기'), findsNWidgets(2));

    final startButtonSize = tester.getSize(find.byType(ElevatedButton).first);
    expect(startButtonSize.height, greaterThanOrEqualTo(AppConfig.minButtonHeight));
  });

  testWidgets('REQ-001: 활성 시나리오가 0건이면 빈 상태 안내 문구와 재조회 버튼을 표시한다',
      (WidgetTester tester) async {
    var requestCount = 0;
    final client = MockClient((request) async {
      requestCount += 1;
      if (requestCount == 1) {
        return http.Response.bytes(
          utf8.encode('[]'),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      final payload = [
        {
          'id': 1,
          'title': '카페 주문 연습',
          'description': '5단계 카페 키오스크 연습입니다.',
          'displayOrder': 1,
          'timeLimitSeconds': 300,
          'maxMistakesForPass': 3,
        },
      ];
      return http.Response.bytes(
        utf8.encode(jsonEncode(payload)),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    await tester.pumpWidget(buildTestApp(KioskApiService(client: client)));
    await tester.pumpAndSettle();

    expect(find.text('현재 이용 가능한 연습이 없습니다.'), findsOneWidget);
    expect(find.text('목록 다시 불러오기'), findsOneWidget);

    await tester.tap(find.text('목록 다시 불러오기'));
    await tester.pumpAndSettle();

    expect(requestCount, 2);
    expect(find.text('카페 주문 연습'), findsOneWidget);
  });

  testWidgets('REQ-001: API 오류 시 오류 화면과 다시 시도하기 버튼이 동작한다',
      (WidgetTester tester) async {
    var requestCount = 0;
    final client = MockClient((request) async {
      requestCount += 1;
      if (requestCount == 1) {
        return http.Response.bytes(
          utf8.encode(jsonEncode({
            'code': 'INTERNAL_ERROR',
            'message': '일시적인 서버 오류입니다.',
          })),
          500,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response.bytes(
        utf8.encode('[]'),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    await tester.pumpWidget(buildTestApp(KioskApiService(client: client)));
    await tester.pumpAndSettle();

    expect(find.text('일시적인 서버 오류입니다.'), findsOneWidget);
    expect(find.text('다시 시도하기'), findsOneWidget);

    await tester.tap(find.text('다시 시도하기'));
    await tester.pumpAndSettle();

    expect(requestCount, 2);
    expect(find.text('현재 이용 가능한 연습이 없습니다.'), findsOneWidget);
  });
}
