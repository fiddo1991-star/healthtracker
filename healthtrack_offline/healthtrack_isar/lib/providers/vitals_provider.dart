import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../models/vital_record_model.dart';
import '../services/database_service.dart';

// ── Vitals stream ─────────────────────────────────────────────────────────
final vitalsProvider = StreamProvider<List<VitalRecord>>((ref) {
  final db = DatabaseService.instance.db;
  return db.vitalRecords
      .where()
      .sortByTimestampDesc()
      .watch(fireImmediately: true);
});

// ── Report Data ───────────────────────────────────────────────────────────
class ReportData {
  final double? avgSystolic;
  final double? avgDiastolic;
  final double? avgSugar;
  final int recordCount;

  const ReportData({
    this.avgSystolic,
    this.avgDiastolic,
    this.avgSugar,
    required this.recordCount,
  });

  bool get hasData => recordCount > 0;
}

ReportData _compute(List<VitalRecord> records) {
  if (records.isEmpty) return const ReportData(recordCount: 0);

  final bp = records.where((r) => r.type == VitalType.bloodPressure).toList();
  final sg = records.where((r) => r.type == VitalType.bloodSugar).toList();

  double? avgSys, avgDia, avgSugar;

  if (bp.isNotEmpty) {
    avgSys = bp.map((r) => r.systolic ?? 0).reduce((a, b) => a + b) / bp.length;
    avgDia = bp.map((r) => r.diastolic ?? 0).reduce((a, b) => a + b) / bp.length;
  }

  if (sg.isNotEmpty) {
    avgSugar = sg.map((r) => r.sugarValue ?? 0).reduce((a, b) => a + b) / sg.length;
  }

  return ReportData(
    avgSystolic: avgSys,
    avgDiastolic: avgDia,
    avgSugar: avgSugar,
    recordCount: records.length,
  );
}

// ── Report providers ──────────────────────────────────────────────────────
final weeklyReportProvider = FutureProvider<ReportData>((ref) async {
  final db = DatabaseService.instance.db;
  final since = DateTime.now().subtract(const Duration(days: 7));
  final records = await db.vitalRecords
      .filter()
      .timestampGreaterThan(since)
      .findAll();
  return _compute(records);
});

final monthlyReportProvider = FutureProvider<ReportData>((ref) async {
  final db = DatabaseService.instance.db;
  final since = DateTime.now().subtract(const Duration(days: 30));
  final records = await db.vitalRecords
      .filter()
      .timestampGreaterThan(since)
      .findAll();
  return _compute(records);
});

// ── Vitals Notifier ───────────────────────────────────────────────────────
class VitalsNotifier extends AsyncNotifier<void> {
  Isar get _db => DatabaseService.instance.db;

  @override
  Future<void> build() async {}

  Future<void> addVital(VitalRecord record) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _db.writeTxn(() => _db.vitalRecords.put(record));
      // Invalidate report caches
    });
  }

  Future<void> deleteVital(int id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _db.writeTxn(() => _db.vitalRecords.delete(id));
    });
  }
}

final vitalsNotifierProvider =
    AsyncNotifierProvider<VitalsNotifier, void>(VitalsNotifier.new);
