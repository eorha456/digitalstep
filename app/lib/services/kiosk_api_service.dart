import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/scenario_models.dart';
import '../models/session_models.dart';

class ApiException implements Exception {
  final int statusCode;
  final String code;
  final String message;

  const ApiException({
    required this.statusCode,
    required this.code,
    required this.message,
  });

  @override
  String toString() => message;
}

class KioskApiService {
  final http.Client _client;

  KioskApiService({http.Client? client}) : _client = client ?? http.Client();

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final base = Uri.parse('${AppConfig.baseUrl}$path');
    return queryParameters == null
        ? base
        : base.replace(queryParameters: queryParameters);
  }

  Map<String, String> get _jsonHeaders => const {
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      };

  Future<List<Scenario>> fetchScenarios() async {
    final response = await _send(() => _client.get(_uri('/api/scenarios')));
    final list = _decodeJson(response) as List<dynamic>;
    return list
        .map((item) => Scenario.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<KioskStepModel>> fetchScenarioSteps(int scenarioId) async {
    final response = await _send(
      () => _client.get(_uri('/api/scenarios/$scenarioId/steps')),
    );
    final list = _decodeJson(response) as List<dynamic>;
    return list
        .map((item) => KioskStepModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<SessionSummary> createSession(int scenarioId) async {
    final response = await _send(
      () => _client.post(
        _uri('/api/sessions'),
        headers: _jsonHeaders,
        body: jsonEncode({'scenarioId': scenarioId}),
      ),
    );
    return SessionSummary.fromJson(
      _decodeJson(response) as Map<String, dynamic>,
    );
  }

  Future<AttemptResult> recordAttempt({
    required int sessionId,
    required int stepOrder,
    required String tappedTargetKey,
    required int dwellTimeMs,
  }) async {
    final response = await _send(
      () => _client.post(
        _uri('/api/sessions/$sessionId/attempts'),
        headers: _jsonHeaders,
        body: jsonEncode({
          'stepOrder': stepOrder,
          'tappedTargetKey': tappedTargetKey,
          'dwellTimeMs': dwellTimeMs,
        }),
      ),
    );
    return AttemptResult.fromJson(
      _decodeJson(response) as Map<String, dynamic>,
    );
  }

  Future<CompleteSessionResult> completeSession({
    required int sessionId,
    String? requestedStatus,
  }) async {
    final body = requestedStatus == null
        ? null
        : jsonEncode({'requestedStatus': requestedStatus});
    final response = await _send(
      () => _client.post(
        _uri('/api/sessions/$sessionId/complete'),
        headers: _jsonHeaders,
        body: body,
      ),
    );
    return CompleteSessionResult.fromJson(
      _decodeJson(response) as Map<String, dynamic>,
    );
  }

  Future<PagedSessions> fetchSessions({int page = 0, int size = 10}) async {
    final response = await _send(
      () => _client.get(
        _uri('/api/sessions', {
          'page': '$page',
          'size': '$size',
        }),
      ),
    );
    return PagedSessions.fromJson(
      _decodeJson(response) as Map<String, dynamic>,
    );
  }

  Future<SessionDetail> fetchSessionDetail(int sessionId) async {
    final response = await _send(
      () => _client.get(_uri('/api/sessions/$sessionId')),
    );
    return SessionDetail.fromJson(
      _decodeJson(response) as Map<String, dynamic>,
    );
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(AppConfig.requestTimeout);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response;
      }
      throw _parseError(response);
    } on TimeoutException {
      throw const ApiException(
        statusCode: 408,
        code: 'TIMEOUT',
        message: '서버 응답이 30초를 초과했습니다. 잠시 후 다시 시도해 주세요.',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        statusCode: 0,
        code: 'NETWORK_ERROR',
        message: '서버에 연결할 수 없습니다. 주소와 네트워크 상태를 확인해 주세요. ($e)',
      );
    }
  }

  dynamic _decodeJson(http.Response response) {
    final decodedBody = utf8.decode(response.bodyBytes);
    if (decodedBody.trim().isEmpty) {
      return {};
    }
    return jsonDecode(decodedBody);
  }

  ApiException _parseError(http.Response response) {
    try {
      final decoded = _decodeJson(response) as Map<String, dynamic>;
      return ApiException(
        statusCode: response.statusCode,
        code: decoded['code'] as String? ?? 'ERROR',
        message: decoded['message'] as String? ?? '요청 처리 중 오류가 발생했습니다.',
      );
    } catch (_) {
      return ApiException(
        statusCode: response.statusCode,
        code: 'HTTP_${response.statusCode}',
        message: '요청 처리 중 오류가 발생했습니다. (코드: ${response.statusCode})',
      );
    }
  }
}
