import 'dart:math';
import 'package:intl/intl.dart';

// ── Tip Calculator ────────────────────────────────────────────────────────────
class TipCalculator {
  static TipResult calculate({
    required double billAmount,
    required double tipPercent,
    required int splitCount,
  }) {
    final tip = billAmount * tipPercent / 100;
    final total = billAmount + tip;
    final perPerson = splitCount > 0 ? total / splitCount : total;
    final tipPerPerson = splitCount > 0 ? tip / splitCount : tip;
    return TipResult(
      bill: billAmount,
      tipPercent: tipPercent,
      tipAmount: tip,
      total: total,
      splitCount: splitCount,
      perPerson: perPerson,
      tipPerPerson: tipPerPerson,
    );
  }
}

class TipResult {
  final double bill, tipPercent, tipAmount, total, perPerson, tipPerPerson;
  final int splitCount;
  TipResult({
    required this.bill,
    required this.tipPercent,
    required this.tipAmount,
    required this.total,
    required this.splitCount,
    required this.perPerson,
    required this.tipPerPerson,
  });
}

// ── Discount Calculator ───────────────────────────────────────────────────────
class DiscountCalculator {
  static DiscountResult calculate({
    required double originalPrice,
    required double discountPercent,
    double taxPercent = 0,
  }) {
    final discountAmt = originalPrice * discountPercent / 100;
    final priceAfterDiscount = originalPrice - discountAmt;
    final taxAmt = priceAfterDiscount * taxPercent / 100;
    final finalPrice = priceAfterDiscount + taxAmt;
    return DiscountResult(
      originalPrice: originalPrice,
      discountPercent: discountPercent,
      discountAmount: discountAmt,
      priceAfterDiscount: priceAfterDiscount,
      taxPercent: taxPercent,
      taxAmount: taxAmt,
      finalPrice: finalPrice,
      totalSaved: discountAmt,
    );
  }
}

class DiscountResult {
  final double originalPrice, discountPercent, discountAmount;
  final double priceAfterDiscount, taxPercent, taxAmount, finalPrice, totalSaved;
  DiscountResult({
    required this.originalPrice,
    required this.discountPercent,
    required this.discountAmount,
    required this.priceAfterDiscount,
    required this.taxPercent,
    required this.taxAmount,
    required this.finalPrice,
    required this.totalSaved,
  });
}

// ── Loan / EMI Calculator ─────────────────────────────────────────────────────
class LoanCalculator {
  /// Calculate EMI using standard formula: EMI = P × r × (1+r)^n / ((1+r)^n - 1)
  static LoanResult calculate({
    required double principal,
    required double annualRate,
    required int tenureMonths,
  }) {
    if (tenureMonths <= 0 || principal <= 0) {
      return LoanResult(
        principal: principal,
        annualRate: annualRate,
        tenureMonths: tenureMonths,
        emi: 0,
        totalPayment: 0,
        totalInterest: 0,
      );
    }
    if (annualRate == 0) {
      final emi = principal / tenureMonths;
      return LoanResult(
        principal: principal,
        annualRate: annualRate,
        tenureMonths: tenureMonths,
        emi: emi,
        totalPayment: principal,
        totalInterest: 0,
      );
    }
    final r = annualRate / 12 / 100;
    final n = tenureMonths;
    final emi = principal * r * pow(1 + r, n) / (pow(1 + r, n) - 1);
    final totalPayment = emi * n;
    final totalInterest = totalPayment - principal;
    return LoanResult(
      principal: principal,
      annualRate: annualRate,
      tenureMonths: tenureMonths,
      emi: emi,
      totalPayment: totalPayment,
      totalInterest: totalInterest,
    );
  }
}

class LoanResult {
  final double principal, annualRate, emi, totalPayment, totalInterest;
  final int tenureMonths;
  LoanResult({
    required this.principal,
    required this.annualRate,
    required this.tenureMonths,
    required this.emi,
    required this.totalPayment,
    required this.totalInterest,
  });
  int get tenureYears => tenureMonths ~/ 12;
  int get remainderMonths => tenureMonths % 12;
}

// ── Percentage Calculator ─────────────────────────────────────────────────────
class PercentageCalculator {
  /// What is X% of Y?
  static double percentOf(double percent, double value) =>
      value * percent / 100;

  /// X is what percent of Y?
  static double whatPercent(double part, double whole) =>
      whole == 0 ? 0 : (part / whole) * 100;

  /// Percent increase from old to new
  static double percentChange(double oldVal, double newVal) =>
      oldVal == 0 ? 0 : ((newVal - oldVal) / oldVal) * 100;
}

// ── Fuel Cost Calculator ──────────────────────────────────────────────────────
class FuelCalculator {
  /// Calculate fuel cost for a trip
  static FuelResult calculate({
    required double distance,
    required double fuelEfficiency, // km/L or miles/gallon
    required double fuelPrice, // per liter or gallon
  }) {
    if (fuelEfficiency <= 0) {
      return FuelResult(
          distance: distance,
          efficiency: fuelEfficiency,
          fuelPrice: fuelPrice,
          fuelNeeded: 0,
          totalCost: 0);
    }
    final fuelNeeded = distance / fuelEfficiency;
    final totalCost = fuelNeeded * fuelPrice;
    return FuelResult(
      distance: distance,
      efficiency: fuelEfficiency,
      fuelPrice: fuelPrice,
      fuelNeeded: fuelNeeded,
      totalCost: totalCost,
    );
  }
}

class FuelResult {
  final double distance, efficiency, fuelPrice, fuelNeeded, totalCost;
  FuelResult({
    required this.distance,
    required this.efficiency,
    required this.fuelPrice,
    required this.fuelNeeded,
    required this.totalCost,
  });
  double get costPerKm => distance > 0 ? totalCost / distance : 0;
}

// ── Number Base / System Converter ────────────────────────────────────────────
class NumberBaseConverter {
  static const bases = {
    'Binary (Base 2)': 2,
    'Octal (Base 8)': 8,
    'Decimal (Base 10)': 10,
    'Hexadecimal (Base 16)': 16,
  };

  /// Convert a number string from one base to another
  static String? convert(String value, int fromBase, int toBase) {
    try {
      final decVal = int.parse(value.trim(), radix: fromBase);
      return decVal.toRadixString(toBase).toUpperCase();
    } catch (_) {
      return null;
    }
  }

  /// Get all representations of a decimal number
  static Map<String, String> allRepresentations(int value) {
    return {
      'Decimal': value.toString(),
      'Binary': value.toRadixString(2),
      'Octal': value.toRadixString(8),
      'Hexadecimal': value.toRadixString(16).toUpperCase(),
    };
  }
}

// ── Speed / Distance / Time Calculator ────────────────────────────────────────
class SpeedDistanceTimeCalculator {
  /// Calculate the missing value given two of three: speed, distance, time
  static SpeedDistTimeResult calculate({
    double? speed, // km/h
    double? distance, // km
    double? timeHours, // hours
  }) {
    if (speed != null && distance != null) {
      // Find time
      final t = speed > 0 ? distance / speed : 0.0;
      return SpeedDistTimeResult(speed: speed, distance: distance, timeHours: t);
    } else if (speed != null && timeHours != null) {
      // Find distance
      final d = speed * timeHours;
      return SpeedDistTimeResult(speed: speed, distance: d, timeHours: timeHours);
    } else if (distance != null && timeHours != null) {
      // Find speed
      final s = timeHours > 0 ? distance / timeHours : 0.0;
      return SpeedDistTimeResult(speed: s, distance: distance, timeHours: timeHours);
    }
    return SpeedDistTimeResult(speed: 0, distance: 0, timeHours: 0);
  }
}

class SpeedDistTimeResult {
  final double speed, distance, timeHours;
  SpeedDistTimeResult({
    required this.speed,
    required this.distance,
    required this.timeHours,
  });
  int get hours => timeHours.floor();
  int get minutes => ((timeHours - hours) * 60).round();
  String get timeFormatted {
    final h = hours;
    final m = minutes;
    if (h == 0) return '${m}min';
    if (m == 0) return '${h}h';
    return '${h}h ${m}min';
  }
}

// ── Number formatter ──────────────────────────────────────────────────────────
String fmtNum(double v) {
  if (v == v.truncateToDouble() && v.abs() < 1e15) {
    return NumberFormat('#,##0').format(v);
  }
  if (v.abs() >= 1e15 || (v.abs() < 1e-4 && v != 0)) {
    return v.toStringAsExponential(4);
  }
  return NumberFormat('#,##0.########')
      .format(v)
      .replaceAll(RegExp(r'\.?0+$'), '');
}

String fmtCurrency(double v) {
  return NumberFormat('#,##0.##').format(v);
}

// ── BMI Calculator ────────────────────────────────────────────────────────────
class BmiCalculator {
  static BmiResult calculate({required double weightKg, required double heightCm}) {
    if (weightKg <= 0 || heightCm <= 0) {
      return BmiResult(bmi: 0, category: 'Unknown', weightKg: weightKg, heightCm: heightCm);
    }
    final heightM = heightCm / 100;
    final bmi = weightKg / (heightM * heightM);
    String category;
    if (bmi < 18.5) category = 'Underweight';
    else if (bmi < 25) category = 'Normal';
    else if (bmi < 30) category = 'Overweight';
    else category = 'Obese';
    return BmiResult(bmi: bmi, category: category, weightKg: weightKg, heightCm: heightCm);
  }
}

class BmiResult {
  final double bmi, weightKg, heightCm;
  final String category;
  BmiResult({required this.bmi, required this.category, required this.weightKg, required this.heightCm});
}

// ── Date Difference Calculator ────────────────────────────────────────────────
class DateDiffCalculator {
  static DateDiffResult calculate(DateTime from, DateTime to) {
    if (from.isAfter(to)) {
      final temp = from;
      from = to;
      to = temp;
    }
    
    int years = to.year - from.year;
    int months = to.month - from.month;
    int days = to.day - from.day;
    
    if (days < 0) {
      months--;
      final prevMonth = DateTime(to.year, to.month, 0);
      days += prevMonth.day;
    }
    
    if (months < 0) {
      years--;
      months += 12;
    }
    
    final totalDays = to.difference(from).inDays;
    
    return DateDiffResult(
      years: years,
      months: months,
      days: days,
      totalDays: totalDays,
      totalWeeks: totalDays ~/ 7,
      totalHours: totalDays * 24,
    );
  }
}

class DateDiffResult {
  final int years, months, days, totalDays, totalWeeks, totalHours;
  DateDiffResult({
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
    required this.totalWeeks,
    required this.totalHours,
  });
}

// ── Interest Calculator ───────────────────────────────────────────────────────
class InterestCalculator {
  static InterestResult simpleInterest({
    required double principal,
    required double ratePercent,
    required double timeYears,
  }) {
    final interest = (principal * ratePercent * timeYears) / 100;
    return InterestResult(
      principal: principal,
      rate: ratePercent,
      time: timeYears,
      interest: interest,
      total: principal + interest,
    );
  }

  static InterestResult compoundInterest({
    required double principal,
    required double ratePercent,
    required double timeYears,
    int n = 12, // Compounded monthly by default
  }) {
    final rateDecimal = ratePercent / 100;
    final total = principal * pow(1 + (rateDecimal / n), n * timeYears);
    final interest = total - principal;
    return InterestResult(
      principal: principal,
      rate: ratePercent,
      time: timeYears,
      interest: interest,
      total: total,
    );
  }
}

class InterestResult {
  final double principal;
  final double rate;
  final double time;
  final double interest;
  final double total;
  InterestResult({
    required this.principal,
    required this.rate,
    required this.time,
    required this.interest,
    required this.total,
  });
}

// ── Age Calculator ────────────────────────────────────────────────────────────
class AgeCalculator {
  static DateDiffResult? calculate(DateTime dob) {
    if (dob.isAfter(DateTime.now())) return null;
    return DateDiffCalculator.calculate(dob, DateTime.now());
  }
}

// ── Math Parser (Simple Evaluator) ────────────────────────────────────────────
class MathParser {
  final String _expr;
  int _pos = 0;

  MathParser(this._expr);

  double parse() {
    _pos = 0;
    final val = _parseExpression();
    if (_pos < _expr.length) throw Exception("Unexpected character");
    return val;
  }

  double _parseExpression() {
    double val = _parseTerm();
    while (true) {
      if (_consume('+')) val += _parseTerm();
      else if (_consume('-')) val -= _parseTerm();
      else return val;
    }
  }

  double _parseTerm() {
    double val = _parseFactor();
    while (true) {
      if (_consume('*')) val *= _parseFactor();
      else if (_consume('/')) val /= _parseFactor();
      else return val;
    }
  }

  double _parseFactor() {
    if (_consume('+')) return _parseFactor();
    if (_consume('-')) return -_parseFactor();
    
    double val;
    if (_consume('(')) {
      val = _parseExpression();
      if (!_consume(')')) throw Exception("Missing closing parenthesis");
    } else {
      int start = _pos;
      while (_pos < _expr.length && 
             (RegExp(r'[0-9.]').hasMatch(_expr[_pos]))) {
        _pos++;
      }
      if (_pos == start) throw Exception("Unexpected character at $_pos");
      val = double.parse(_expr.substring(start, _pos));
    }

    if (_consume('^')) {
      val = pow(val, _parseFactor()).toDouble();
    }
    
    return val;
  }

  bool _consume(String char) {
    while (_pos < _expr.length && _expr[_pos] == ' ') _pos++;
    if (_pos < _expr.length && _expr[_pos] == char) {
      _pos++;
      return true;
    }
    return false;
  }
}
