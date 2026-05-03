import 'dart:math';
import 'package:intl/intl.dart';
import '../../data/models/calculation_record.dart';
import 'calculators.dart';
import 'unit_converter.dart';

class MagicResult {
  final String input;
  final String formula;
  final String result;
  final String? error;
  final IntentType intent;
  final Map<String, String> breakdown;

  const MagicResult({
    required this.input,
    required this.formula,
    required this.result,
    this.error,
    required this.intent,
    this.breakdown = const {},
  });

  bool get isError => error != null;

  static MagicResult errorResult(String input, String message) => MagicResult(
        input: input,
        formula: '',
        result: '',
        error: message,
        intent: IntentType.unknown,
      );
}

/// Core intelligence engine – parses free-form text and routes to the
/// correct calculator or converter.
class MagicEngine {
  MagicEngine._();

  static MagicResult process(String raw) {
    final input = raw.trim();
    if (input.isEmpty) {
      return MagicResult.errorResult(input, 'Type anything to calculate…');
    }

    final lower = input.toLowerCase();

    // Priority order: specific intents before generic math
    try {
      if (_looksLikeAge(lower)) return _calcAge(input, lower);
      if (_looksLikeSimpleInterest(lower)) return _calcSimpleInterest(input, lower);
      if (_looksLikeCompoundInterest(lower)) return _calcCompoundInterest(input, lower);
      if (_looksLikeBmi(lower)) return _calcBmi(input, lower);
      if (_looksLikeDateDiff(lower)) return _calcDateDiff(input, lower);
      if (_looksLikeUnitConversion(lower)) return _convertUnit(input, lower);
      return _evalMath(input, lower);
    } catch (e) {
      return MagicResult.errorResult(
        input,
        'Could not understand that. Try: "2+3", "10 km to m", "age from 1 jan 2000"',
      );
    }
  }

  // ── AGE ──────────────────────────────────────────────────────────────────
  static bool _looksLikeAge(String s) {
    return RegExp(r'\bage\b').hasMatch(s) ||
        s.contains('born on') ||
        s.contains('born in') ||
        (s.contains('from') && RegExp(r'\d{4}').hasMatch(s) && !s.contains('interest'));
  }

  static MagicResult _calcAge(String input, String lower) {
    final date = _parseDate(lower);
    if (date == null) {
      return MagicResult.errorResult(
          input, 'Could not parse date. Try: "age from 1 jan 2000"');
    }
    final result = AgeCalculator.calculate(date);
    if (result == null) {
      return MagicResult.errorResult(input, 'Birth date cannot be in the future');
    }
    return MagicResult(
      input: input,
      formula: 'Age from ${DateFormat('d MMM yyyy').format(date)} to today',
      result: '${result.years} years, ${result.months} months, ${result.days} days',
      intent: IntentType.age,
      breakdown: {
        'Years': result.years.toString(),
        'Months': result.months.toString(),
        'Days (remainder)': result.days.toString(),
        'Total Days': result.totalDays.toString(),
        'Total Weeks': result.totalWeeks.toString(),
        'Total Hours': result.totalHours.toString(),
      },
    );
  }

  // ── SIMPLE INTEREST ───────────────────────────────────────────────────────
  static bool _looksLikeSimpleInterest(String s) =>
      s.contains('simple interest') || (s.startsWith('si ') && RegExp(r'\d').hasMatch(s));

  static MagicResult _calcSimpleInterest(String input, String lower) {
    final nums = RegExp(r'(\d+(?:\.\d+)?)')
        .allMatches(lower)
        .map((m) => double.parse(m.group(1)!))
        .toList();
    if (nums.length < 3) {
      return MagicResult.errorResult(
          input, 'Need 3 numbers: "simple interest 10000 5% 2 years"');
    }
    final r = InterestCalculator.simpleInterest(
      principal: nums[0],
      ratePercent: nums[1],
      timeYears: nums[2],
    );
    return MagicResult(
      input: input,
      formula: 'SI = (P × R × T) / 100 = (${fmtNum(r.principal)} × ${r.rate}% × ${r.time}yr) / 100',
      result: 'Total: ${fmtNum(r.total)}',
      intent: IntentType.simpleInterest,
      breakdown: {
        'Principal': fmtNum(r.principal),
        'Rate': '${r.rate}%',
        'Time': '${r.time} years',
        'Interest Earned': fmtNum(r.interest),
        'Total Amount': fmtNum(r.total),
      },
    );
  }

  // ── COMPOUND INTEREST ─────────────────────────────────────────────────────
  static bool _looksLikeCompoundInterest(String s) =>
      s.contains('compound interest') || s.contains('ci ');

  static MagicResult _calcCompoundInterest(String input, String lower) {
    final nums = RegExp(r'(\d+(?:\.\d+)?)')
        .allMatches(lower)
        .map((m) => double.parse(m.group(1)!))
        .toList();
    if (nums.length < 3) {
      return MagicResult.errorResult(
          input, 'Need 3 numbers: "compound interest 10000 5% 2 years"');
    }
    final r = InterestCalculator.compoundInterest(
      principal: nums[0],
      ratePercent: nums[1],
      timeYears: nums[2],
    );
    return MagicResult(
      input: input,
      formula: 'CI = P(1 + r/n)^(nt)  P=${fmtNum(r.principal)}, r=${r.rate}%, t=${r.time}yr, n=12',
      result: 'Total: ${fmtNum(r.total)}',
      intent: IntentType.compoundInterest,
      breakdown: {
        'Principal': fmtNum(r.principal),
        'Rate': '${r.rate}%',
        'Time': '${r.time} years',
        'Compounded': 'Monthly (n=12)',
        'Interest Earned': fmtNum(r.interest),
        'Total Amount': fmtNum(r.total),
      },
    );
  }

  // ── BMI ───────────────────────────────────────────────────────────────────
  static bool _looksLikeBmi(String s) =>
      s.contains('bmi') ||
      (s.contains('weight') && s.contains('height'));

  static MagicResult _calcBmi(String input, String lower) {
    // Parse weight and height
    double? weight, height;

    // kg pattern
    final kgM = RegExp(r'(\d+(?:\.\d+)?)\s*kg').firstMatch(lower);
    if (kgM != null) weight = double.parse(kgM.group(1)!);

    // cm pattern
    final cmM = RegExp(r'(\d+(?:\.\d+)?)\s*cm').firstMatch(lower);
    if (cmM != null) height = double.parse(cmM.group(1)!);

    // Fallback: just grab numbers
    if (weight == null || height == null) {
      final nums = RegExp(r'(\d+(?:\.\d+)?)')
          .allMatches(lower)
          .map((m) => double.parse(m.group(1)!))
          .toList();
      if (nums.length >= 2) {
        weight = nums[0];
        height = nums[1];
      }
    }

    if (weight == null || height == null) {
      return MagicResult.errorResult(input, 'Try: "bmi 70kg 175cm"');
    }

    final r = BmiCalculator.calculate(weightKg: weight, heightCm: height);
    return MagicResult(
      input: input,
      formula: 'BMI = weight(kg) / height(m)² = $weight / ${(height / 100).toStringAsFixed(2)}²',
      result: '${r.bmi.toStringAsFixed(2)} – ${r.category}',
      intent: IntentType.bmi,
      breakdown: {
        'Weight': '$weight kg',
        'Height': '$height cm',
        'BMI': r.bmi.toStringAsFixed(2),
        'Category': r.category,
      },
    );
  }

  // ── DATE DIFFERENCE ───────────────────────────────────────────────────────
  static bool _looksLikeDateDiff(String s) =>
      (s.contains('difference') || s.contains('days between') || s.contains('days from')) &&
      RegExp(r'\d').hasMatch(s);

  static MagicResult _calcDateDiff(String input, String lower) {
    // Find all date-like strings
    final parts = lower.split(RegExp(r'\s+(?:to|and|between|from)\s+'));
    if (parts.length < 2) {
      return MagicResult.errorResult(
          input, 'Try: "days from 1 jan 2020 to 1 jan 2024"');
    }

    final d1 = _parseDate(parts.first);
    final d2 = _parseDate(parts.last);

    if (d1 == null || d2 == null) {
      return MagicResult.errorResult(
          input, 'Could not parse dates. Try: "difference 1/1/2020 to 1/1/2024"');
    }

    final r = DateDiffCalculator.calculate(d1, d2);
    final fmt = DateFormat('d MMM yyyy');
    return MagicResult(
      input: input,
      formula: '${fmt.format(d1)} → ${fmt.format(d2)}',
      result: '${r.totalDays} days',
      intent: IntentType.dateDiff,
      breakdown: {
        'From': fmt.format(d1),
        'To': fmt.format(d2),
        'Difference': '${r.years} yr, ${r.months} mo, ${r.days} d',
        'Total Days': r.totalDays.toString(),
        'Total Weeks': r.totalWeeks.toString(),
        'Total Hours': r.totalHours.toString(),
      },
    );
  }

  // ── UNIT CONVERSION ───────────────────────────────────────────────────────
  static bool _looksLikeUnitConversion(String s) {
    // "10 km to m", "5.5 kg in lb", "100 c to f"
    return RegExp(
      r'\d+(?:\.\d+)?\s*[a-zA-Z²³/]+\s+(?:to|in|into|=|->|→)\s*[a-zA-Z²³/]+',
    ).hasMatch(s);
  }

  static MagicResult _convertUnit(String input, String lower) {
    final rx = RegExp(
      r'(\d+(?:\.\d+)?)\s*([a-zA-Z²³/]+(?:\s*[a-zA-Z]+)?)\s+(?:to|in|into|=|->|→)\s*([a-zA-Z²³/]+(?:\s*[a-zA-Z]+)?)',
    );
    final m = rx.firstMatch(lower);
    if (m == null) {
      return MagicResult.errorResult(input, 'Try: "10 km to meter"');
    }
    final value = double.parse(m.group(1)!);
    final fromUnit = m.group(2)!.trim();
    final toUnit = m.group(3)!.trim();

    final result = UnitConverter.convert(value, fromUnit, toUnit);
    if (result == null) {
      return MagicResult.errorResult(
          input, 'Cannot convert "$fromUnit" to "$toUnit". Units may be incompatible.');
    }

    final category =
        UnitConverter.getCategory(fromUnit) ?? UnitConverter.getCategory(toUnit) ?? 'Unit';
    return MagicResult(
      input: input,
      formula: '$value $fromUnit → $toUnit',
      result: '${UnitConverter.format(result)} $toUnit',
      intent: IntentType.unitConversion,
      breakdown: {
        'Category': category,
        'Input': '$value $fromUnit',
        'Output': '${UnitConverter.format(result)} $toUnit',
      },
    );
  }

  // ── MATH EXPRESSION ───────────────────────────────────────────────────────
  static MagicResult _evalMath(String input, String lower) {
    // Sanitise: replace unicode operators, strip commas
    var expr = lower
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll(',', '')
        .replaceAll('**', '^');

    final value = MathParser(expr).parse();
    return MagicResult(
      input: input,
      formula: expr.trim(),
      result: fmtNum(value),
      intent: IntentType.math,
    );
  }

  // ── DATE PARSING HELPER ───────────────────────────────────────────────────
  static DateTime? _parseDate(String s) {
    // Try various formats
    final formats = [
      'dd/MM/yyyy', 'MM/dd/yyyy', 'yyyy-MM-dd',
      'd MMM yyyy', 'MMM d yyyy', 'MMMM d yyyy',
      'd MMMM yyyy', 'dd-MM-yyyy', 'MM-dd-yyyy',
    ];

    // Clean and normalise
    final cleaned = s
        .replaceAll(RegExp(r'\s*(age|from|born|on|since|calculate|what is my|difference|to|between|days)\s*'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    for (final fmt in formats) {
      try {
        return DateFormat(fmt).parseStrict(cleaned);
      } catch (_) {}
    }

    // Try matching "1 jan 2000" or "jan 1 2000" patterns
    final months = {
      'jan': 1, 'january': 1, 'feb': 2, 'february': 2,
      'mar': 3, 'march': 3, 'apr': 4, 'april': 4,
      'may': 5, 'jun': 6, 'june': 6, 'jul': 7, 'july': 7,
      'aug': 8, 'august': 8, 'sep': 9, 'september': 9,
      'oct': 10, 'october': 10, 'nov': 11, 'november': 11,
      'dec': 12, 'december': 12,
    };

    // "1 jan 2000" or "jan 1 2000"
    final rx1 = RegExp(
      r'(\d{1,2})\s+(jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|jun(?:e)?|jul(?:y)?|aug(?:ust)?|sep(?:tember)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)\s+(\d{4})',
    );
    final rx2 = RegExp(
      r'(jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|jun(?:e)?|jul(?:y)?|aug(?:ust)?|sep(?:tember)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)\s+(\d{1,2})\s*,?\s*(\d{4})',
    );

    Match? match = rx1.firstMatch(cleaned) ?? rx2.firstMatch(cleaned);
    if (match != null) {
      try {
        if (match.groupCount == 3) {
          if (RegExp(r'\d').hasMatch(match.group(1)![0])) {
            // "1 jan 2000"
            final day = int.parse(match.group(1)!);
            final month = months[match.group(2)!.substring(0, 3)] ?? 1;
            final year = int.parse(match.group(3)!);
            return DateTime(year, month, day);
          } else {
            // "jan 1 2000"
            final month = months[match.group(1)!.substring(0, 3)] ?? 1;
            final day = int.parse(match.group(2)!);
            final year = int.parse(match.group(3)!);
            return DateTime(year, month, day);
          }
        }
      } catch (_) {}
    }

    // "year only" fallback
    final yearMatch = RegExp(r'\b(\d{4})\b').firstMatch(cleaned);
    if (yearMatch != null) {
      return DateTime(int.parse(yearMatch.group(1)!), 1, 1);
    }

    return null;
  }
}
