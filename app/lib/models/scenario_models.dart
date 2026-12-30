import 'dart:convert';

class Scenario {
  final int id;
  final String title;
  final String description;
  final int displayOrder;
  final int timeLimitSeconds;
  final int maxMistakesForPass;

  const Scenario({
    required this.id,
    required this.title,
    required this.description,
    required this.displayOrder,
    required this.timeLimitSeconds,
    required this.maxMistakesForPass,
  });

  factory Scenario.fromJson(Map<String, dynamic> json) {
    return Scenario(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String,
      displayOrder: (json['displayOrder'] as num).toInt(),
      timeLimitSeconds: (json['timeLimitSeconds'] as num).toInt(),
      maxMistakesForPass: (json['maxMistakesForPass'] as num).toInt(),
    );
  }
}

class StepOption {
  final String key;
  final String label;

  const StepOption({
    required this.key,
    required this.label,
  });

  factory StepOption.fromJson(Map<String, dynamic> json) {
    return StepOption(
      key: json['key'] as String,
      label: json['label'] as String,
    );
  }
}

class KioskStepModel {
  final int id;
  final int stepOrder;
  final String instructionText;
  final String expectedTargetKey;
  final String hintText;
  final int hintAfterMistakes;
  final List<StepOption> options;

  const KioskStepModel({
    required this.id,
    required this.stepOrder,
    required this.instructionText,
    required this.expectedTargetKey,
    required this.hintText,
    required this.hintAfterMistakes,
    required this.options,
  });

  factory KioskStepModel.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['optionsJson'] as String? ?? '[]';
    final decoded = jsonDecode(rawOptions) as List<dynamic>;
    return KioskStepModel(
      id: (json['id'] as num).toInt(),
      stepOrder: (json['stepOrder'] as num).toInt(),
      instructionText: json['instructionText'] as String,
      expectedTargetKey: json['expectedTargetKey'] as String,
      hintText: json['hintText'] as String,
      hintAfterMistakes: (json['hintAfterMistakes'] as num).toInt(),
      options: decoded
          .map((item) => StepOption.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
