import 'package:hive/hive.dart';
import '../models/calculation_record.dart';

class HistoryRepository {
  static const String _boxName = 'calculations';

  Box<Map> get _box => Hive.box<Map>(_boxName);

  /// Save a new calculation record
  Future<void> save(CalculationRecord record) async {
    await _box.put(record.id, record.toMap());
  }

  /// Update an existing record (e.g. user-modified result)
  Future<void> update(CalculationRecord record) async {
    await _box.put(record.id, record.toMap());
  }

  /// Delete a single record by id
  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  /// Delete all records
  Future<void> deleteAll() async {
    await _box.clear();
  }

  /// Fetch all records sorted by timestamp descending
  List<CalculationRecord> fetchAll() {
    return _box.values
        .map((m) => CalculationRecord.fromMap(m))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  /// Fetch only modified records
  List<CalculationRecord> fetchModified() {
    return fetchAll().where((r) => r.isModified).toList();
  }

  /// Search records by input text
  List<CalculationRecord> search(String query) {
    final q = query.toLowerCase();
    return fetchAll()
        .where((r) =>
            r.input.toLowerCase().contains(q) ||
            r.parsedFormula.toLowerCase().contains(q) ||
            r.finalResult.toLowerCase().contains(q))
        .toList();
  }

  /// Check if box is empty
  bool get isEmpty => _box.isEmpty;

  /// Record count
  int get count => _box.length;
}
