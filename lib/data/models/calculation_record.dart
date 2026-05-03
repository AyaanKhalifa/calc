import 'package:uuid/uuid.dart';

enum IntentType {
  math,
  unitConversion,
  age,
  simpleInterest,
  compoundInterest,
  bmi,
  dateDiff,
  basicCalc,
  unknown,
}

class CalculationRecord {
  final String id;
  final String input;
  final String parsedFormula;
  final String systemResult;
  String finalResult;
  final DateTime timestamp;
  bool isModified;
  final IntentType intent;

  CalculationRecord({
    String? id,
    required this.input,
    required this.parsedFormula,
    required this.systemResult,
    required this.finalResult,
    DateTime? timestamp,
    this.isModified = false,
    this.intent = IntentType.unknown,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'input': input,
        'parsedFormula': parsedFormula,
        'systemResult': systemResult,
        'finalResult': finalResult,
        'timestamp': timestamp.toIso8601String(),
        'isModified': isModified,
        'intent': intent.name,
      };

  factory CalculationRecord.fromMap(Map<dynamic, dynamic> map) =>
      CalculationRecord(
        id: map['id'] as String,
        input: map['input'] as String,
        parsedFormula: map['parsedFormula'] as String,
        systemResult: map['systemResult'] as String,
        finalResult: map['finalResult'] as String,
        timestamp: DateTime.parse(map['timestamp'] as String),
        isModified: map['isModified'] as bool,
        intent: IntentType.values.firstWhere(
          (e) => e.name == map['intent'],
          orElse: () => IntentType.unknown,
        ),
      );

  CalculationRecord copyWith({
    String? finalResult,
    bool? isModified,
  }) =>
      CalculationRecord(
        id: id,
        input: input,
        parsedFormula: parsedFormula,
        systemResult: systemResult,
        finalResult: finalResult ?? this.finalResult,
        timestamp: timestamp,
        isModified: isModified ?? this.isModified,
        intent: intent,
      );

  String get intentLabel {
    switch (intent) {
      case IntentType.math:
        return 'Math';
      case IntentType.unitConversion:
        return 'Converter';
      case IntentType.age:
        return 'Age';
      case IntentType.simpleInterest:
        return 'Simple Interest';
      case IntentType.compoundInterest:
        return 'Compound Interest';
      case IntentType.bmi:
        return 'BMI';
      case IntentType.dateDiff:
        return 'Date Diff';
      case IntentType.basicCalc:
        return 'Calculator';
      case IntentType.unknown:
        return 'Unknown';
    }
  }
}
