import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/calculation_record.dart';
import '../../data/repositories/history_repository.dart';
import '../engines/magic_engine.dart';

// ── Repository ────────────────────────────────────────────────────────────────
final historyRepositoryProvider = Provider<HistoryRepository>(
  (_) => HistoryRepository(),
);

// ── Theme ─────────────────────────────────────────────────────────────────────
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (_) => ThemeModeNotifier(),
);

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.dark);

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }

  bool get isDark => state == ThemeMode.dark;
}

// ── Navigation ────────────────────────────────────────────────────────────────
final selectedTabProvider = StateProvider<int>((_) => 0);

// ── History ───────────────────────────────────────────────────────────────────
class HistoryState {
  final List<CalculationRecord> records;
  final String searchQuery;
  final HistoryFilter filter;

  const HistoryState({
    this.records = const [],
    this.searchQuery = '',
    this.filter = HistoryFilter.all,
  });

  HistoryState copyWith({
    List<CalculationRecord>? records,
    String? searchQuery,
    HistoryFilter? filter,
  }) =>
      HistoryState(
        records: records ?? this.records,
        searchQuery: searchQuery ?? this.searchQuery,
        filter: filter ?? this.filter,
      );

  List<CalculationRecord> get filtered {
    var list = records;
    if (filter == HistoryFilter.modified) {
      list = list.where((r) => r.isModified).toList();
    }
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      list = list
          .where((r) =>
              r.input.toLowerCase().contains(q) ||
              r.finalResult.toLowerCase().contains(q) ||
              r.parsedFormula.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }
}

enum HistoryFilter { all, modified }

final historyProvider =
    StateNotifierProvider<HistoryNotifier, HistoryState>((ref) {
  return HistoryNotifier(ref.read(historyRepositoryProvider));
});

class HistoryNotifier extends StateNotifier<HistoryState> {
  final HistoryRepository _repo;

  HistoryNotifier(this._repo) : super(const HistoryState()) {
    _load();
  }

  void _load() {
    state = state.copyWith(records: _repo.fetchAll());
  }

  Future<void> add(CalculationRecord record) async {
    await _repo.save(record);
    _load();
  }

  Future<void> updateFinalResult(String id, String newResult) async {
    final record = state.records.firstWhere((r) => r.id == id);
    final updated = record.copyWith(
      finalResult: newResult,
      isModified: newResult != record.systemResult,
    );
    await _repo.update(updated);
    _load();
  }

  Future<void> deleteRecord(String id) async {
    await _repo.delete(id);
    _load();
  }

  Future<void> deleteAll() async {
    await _repo.deleteAll();
    _load();
  }

  void search(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilter(HistoryFilter filter) {
    state = state.copyWith(filter: filter);
  }
}

// ── Magic Input ───────────────────────────────────────────────────────────────
class MagicInputState {
  final String input;
  final MagicResult? result;
  final String editableResult;
  final bool isProcessing;

  const MagicInputState({
    this.input = '',
    this.result,
    this.editableResult = '',
    this.isProcessing = false,
  });

  bool get hasResult => result != null && !result!.isError;
  bool get isModified =>
      result != null && editableResult != result!.result && editableResult.isNotEmpty;

  MagicInputState copyWith({
    String? input,
    MagicResult? result,
    String? editableResult,
    bool? isProcessing,
  }) =>
      MagicInputState(
        input: input ?? this.input,
        result: result ?? this.result,
        editableResult: editableResult ?? this.editableResult,
        isProcessing: isProcessing ?? this.isProcessing,
      );
}

final magicInputProvider =
    StateNotifierProvider<MagicInputNotifier, MagicInputState>((ref) {
  return MagicInputNotifier(ref);
});

class MagicInputNotifier extends StateNotifier<MagicInputState> {
  final Ref _ref;

  MagicInputNotifier(this._ref) : super(const MagicInputState());

  void setInput(String value) {
    state = state.copyWith(input: value);
  }

  void calculate(String input) {
    if (input.trim().isEmpty) return;
    final result = MagicEngine.process(input);
    state = MagicInputState(
      input: input,
      result: result,
      editableResult: result.isError ? '' : result.result,
    );
  }

  void updateEditableResult(String value) {
    state = state.copyWith(editableResult: value);
  }

  Future<void> saveToHistory() async {
    final s = state;
    if (s.result == null || s.result!.isError) return;
    final record = CalculationRecord(
      input: s.input,
      parsedFormula: s.result!.formula,
      systemResult: s.result!.result,
      finalResult: s.editableResult.isNotEmpty ? s.editableResult : s.result!.result,
      isModified: s.isModified,
      intent: s.result!.intent,
    );
    await _ref.read(historyProvider.notifier).add(record);
  }

  void loadFromHistory(CalculationRecord record) {
    final result = MagicEngine.process(record.input);
    state = MagicInputState(
      input: record.input,
      result: result,
      editableResult: record.finalResult,
    );
  }

  void clear() {
    state = const MagicInputState();
  }
}

// ── Converter Screen State ────────────────────────────────────────────────────
class ConverterState {
  final String selectedCategory;
  final String fromUnit;
  final String toUnit;
  final String inputValue;
  final String result;

  const ConverterState({
    this.selectedCategory = 'Length',
    this.fromUnit = 'm',
    this.toUnit = 'km',
    this.inputValue = '',
    this.result = '',
  });

  ConverterState copyWith({
    String? selectedCategory,
    String? fromUnit,
    String? toUnit,
    String? inputValue,
    String? result,
  }) =>
      ConverterState(
        selectedCategory: selectedCategory ?? this.selectedCategory,
        fromUnit: fromUnit ?? this.fromUnit,
        toUnit: toUnit ?? this.toUnit,
        inputValue: inputValue ?? this.inputValue,
        result: result ?? this.result,
      );
}

final converterProvider =
    StateNotifierProvider<ConverterNotifier, ConverterState>(
        (_) => ConverterNotifier());

class ConverterNotifier extends StateNotifier<ConverterState> {
  ConverterNotifier() : super(const ConverterState());

  void setCategory(String cat) {
    state = state.copyWith(selectedCategory: cat, result: '');
  }

  void setFrom(String unit) {
    state = state.copyWith(fromUnit: unit, result: '');
  }

  void setTo(String unit) {
    state = state.copyWith(toUnit: unit, result: '');
  }

  void setInput(String value) {
    state = state.copyWith(inputValue: value, result: '');
  }

  void convert() {
    final v = double.tryParse(state.inputValue);
    if (v == null) {
      state = state.copyWith(result: 'Invalid number');
      return;
    }
    // import unit_converter here would cause circular; we'll call it via static
    // The screen will directly call UnitConverter.convert
  }

  void setResult(String r) => state = state.copyWith(result: r);
}

// ── Currency Converter State ──────────────────────────────────────────────────
class CurrencyState {
  final String fromCurrency;
  final String toCurrency;
  final String inputValue;
  final String result;

  const CurrencyState({
    this.fromCurrency = 'USD',
    this.toCurrency = 'EUR',
    this.inputValue = '',
    this.result = '',
  });

  CurrencyState copyWith({
    String? fromCurrency,
    String? toCurrency,
    String? inputValue,
    String? result,
  }) =>
      CurrencyState(
        fromCurrency: fromCurrency ?? this.fromCurrency,
        toCurrency: toCurrency ?? this.toCurrency,
        inputValue: inputValue ?? this.inputValue,
        result: result ?? this.result,
      );
}

final currencyProvider = StateNotifierProvider<CurrencyNotifier, CurrencyState>(
    (_) => CurrencyNotifier());

class CurrencyNotifier extends StateNotifier<CurrencyState> {
  CurrencyNotifier() : super(const CurrencyState());

  void setFrom(String code) {
    state = state.copyWith(fromCurrency: code, result: '');
  }

  void setTo(String code) {
    state = state.copyWith(toCurrency: code, result: '');
  }

  void setInput(String value) {
    state = state.copyWith(inputValue: value, result: '');
  }

  void setResult(String r) => state = state.copyWith(result: r);
}
