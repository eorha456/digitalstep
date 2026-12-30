class WeakestStep {
  final int stepOrder;
  final int mistakeCount;
  final int totalDwellTimeMs;
  final String reason;

  const WeakestStep({
    required this.stepOrder,
    required this.mistakeCount,
    required this.totalDwellTimeMs,
    required this.reason,
  });

  factory WeakestStep.fromJson(Map<String, dynamic> json) {
    return WeakestStep(
      stepOrder: (json['stepOrder'] as num).toInt(),
      mistakeCount: (json['mistakeCount'] as num).toInt(),
      totalDwellTimeMs: (json['totalDwellTimeMs'] as num).toInt(),
      reason: json['reason'] as String,
    );
  }
}

class SessionSummary {
  final int sessionId;
  final int scenarioId;
  final String scenarioTitle;
  final String sessionStatus;
  final String? resultGrade;
  final int currentStepOrder;
  final int totalMistakeCount;
  final int totalDurationMs;
  final String startedAt;
  final String? completedAt;

  const SessionSummary({
    required this.sessionId,
    required this.scenarioId,
    required this.scenarioTitle,
    required this.sessionStatus,
    required this.resultGrade,
    required this.currentStepOrder,
    required this.totalMistakeCount,
    required this.totalDurationMs,
    required this.startedAt,
    required this.completedAt,
  });

  factory SessionSummary.fromJson(Map<String, dynamic> json) {
    return SessionSummary(
      sessionId: (json['sessionId'] as num).toInt(),
      scenarioId: (json['scenarioId'] as num).toInt(),
      scenarioTitle: json['scenarioTitle'] as String,
      sessionStatus: json['sessionStatus'] as String,
      resultGrade: json['resultGrade'] as String?,
      currentStepOrder: (json['currentStepOrder'] as num).toInt(),
      totalMistakeCount: (json['totalMistakeCount'] as num).toInt(),
      totalDurationMs: (json['totalDurationMs'] as num).toInt(),
      startedAt: json['startedAt'] as String,
      completedAt: json['completedAt'] as String?,
    );
  }
}

class AttemptResult {
  final int sessionId;
  final int stepOrder;
  final bool isCorrect;
  final int mistakeCountForStep;
  final bool showHint;
  final String? hintText;
  final String feedbackMessage;
  final int nextStepOrder;
  final int totalMistakeCount;
  final int totalDurationMs;

  const AttemptResult({
    required this.sessionId,
    required this.stepOrder,
    required this.isCorrect,
    required this.mistakeCountForStep,
    required this.showHint,
    required this.hintText,
    required this.feedbackMessage,
    required this.nextStepOrder,
    required this.totalMistakeCount,
    required this.totalDurationMs,
  });

  factory AttemptResult.fromJson(Map<String, dynamic> json) {
    return AttemptResult(
      sessionId: (json['sessionId'] as num).toInt(),
      stepOrder: (json['stepOrder'] as num).toInt(),
      isCorrect: json['isCorrect'] as bool,
      mistakeCountForStep: (json['mistakeCountForStep'] as num).toInt(),
      showHint: json['showHint'] as bool,
      hintText: json['hintText'] as String?,
      feedbackMessage: json['feedbackMessage'] as String,
      nextStepOrder: (json['nextStepOrder'] as num).toInt(),
      totalMistakeCount: (json['totalMistakeCount'] as num).toInt(),
      totalDurationMs: (json['totalDurationMs'] as num).toInt(),
    );
  }
}

class CompleteSessionResult {
  final int sessionId;
  final String sessionStatus;
  final String resultGrade;
  final int totalMistakeCount;
  final int totalDurationMs;
  final String completedAt;
  final WeakestStep? weakestStep;
  final String message;

  const CompleteSessionResult({
    required this.sessionId,
    required this.sessionStatus,
    required this.resultGrade,
    required this.totalMistakeCount,
    required this.totalDurationMs,
    required this.completedAt,
    required this.weakestStep,
    required this.message,
  });

  factory CompleteSessionResult.fromJson(Map<String, dynamic> json) {
    final weakest = json['weakestStep'];
    return CompleteSessionResult(
      sessionId: (json['sessionId'] as num).toInt(),
      sessionStatus: json['sessionStatus'] as String,
      resultGrade: json['resultGrade'] as String,
      totalMistakeCount: (json['totalMistakeCount'] as num).toInt(),
      totalDurationMs: (json['totalDurationMs'] as num).toInt(),
      completedAt: json['completedAt'] as String,
      weakestStep: weakest == null
          ? null
          : WeakestStep.fromJson(weakest as Map<String, dynamic>),
      message: json['message'] as String,
    );
  }
}

class AttemptLogItem {
  final int id;
  final int stepOrder;
  final String tappedTargetKey;
  final bool isCorrect;
  final int dwellTimeMs;
  final String attemptedAt;

  const AttemptLogItem({
    required this.id,
    required this.stepOrder,
    required this.tappedTargetKey,
    required this.isCorrect,
    required this.dwellTimeMs,
    required this.attemptedAt,
  });

  factory AttemptLogItem.fromJson(Map<String, dynamic> json) {
    return AttemptLogItem(
      id: (json['id'] as num).toInt(),
      stepOrder: (json['stepOrder'] as num).toInt(),
      tappedTargetKey: json['tappedTargetKey'] as String,
      isCorrect: json['isCorrect'] as bool,
      dwellTimeMs: (json['dwellTimeMs'] as num).toInt(),
      attemptedAt: json['attemptedAt'] as String,
    );
  }
}

class SessionDetail {
  final SessionSummary session;
  final List<AttemptLogItem> attempts;
  final WeakestStep? weakestStep;

  const SessionDetail({
    required this.session,
    required this.attempts,
    required this.weakestStep,
  });

  factory SessionDetail.fromJson(Map<String, dynamic> json) {
    final rawAttempts = json['attempts'] as List<dynamic>? ?? [];
    final weakest = json['weakestStep'];
    return SessionDetail(
      session: SessionSummary.fromJson(json['session'] as Map<String, dynamic>),
      attempts: rawAttempts
          .map((item) => AttemptLogItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      weakestStep: weakest == null
          ? null
          : WeakestStep.fromJson(weakest as Map<String, dynamic>),
    );
  }
}

class PagedSessions {
  final List<SessionSummary> items;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;

  const PagedSessions({
    required this.items,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
  });

  factory PagedSessions.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return PagedSessions(
      items: rawItems
          .map((item) => SessionSummary.fromJson(item as Map<String, dynamic>))
          .toList(),
      page: (json['page'] as num).toInt(),
      size: (json['size'] as num).toInt(),
      totalElements: (json['totalElements'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
    );
  }
}
