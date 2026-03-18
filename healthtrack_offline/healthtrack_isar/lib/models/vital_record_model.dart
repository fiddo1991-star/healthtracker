import 'package:isar/isar.dart';

part 'vital_record_model.g.dart';

// ── Enums ────────────────────────────────────────────────────────────────
enum VitalType { bloodPressure, bloodSugar }
enum SugarType { fasting, random, postMeal }
enum VitalStatus { normal, warning, critical }

@collection
class VitalRecord {
  Id id = Isar.autoIncrement;

  // Stored as string for Isar compatibility
  @Enumerated(EnumType.name)
  late VitalType type;

  int? systolic;
  int? diastolic;
  double? sugarValue;

  @Enumerated(EnumType.name)
  SugarType? sugarType;

  late DateTime timestamp;
  String? notes;

  VitalRecord();

  VitalRecord.create({
    required this.type,
    this.systolic,
    this.diastolic,
    this.sugarValue,
    this.sugarType,
    DateTime? timestamp,
    this.notes,
  }) : timestamp = timestamp ?? DateTime.now();

  // ── Status Logic ────────────────────────────────────────────────────
  VitalStatus get status {
    if (type == VitalType.bloodPressure) return _bpStatus();
    return _sugarStatus();
  }

  VitalStatus _bpStatus() {
    final sys = systolic ?? 0;
    final dia = diastolic ?? 0;
    if (sys >= 140 || dia >= 90) return VitalStatus.critical;
    if (sys >= 120 || dia >= 80) return VitalStatus.warning;
    return VitalStatus.normal;
  }

  VitalStatus _sugarStatus() {
    final sugar = sugarValue ?? 0;
    final isFasting = sugarType == SugarType.fasting;
    if (isFasting) {
      if (sugar >= 126) return VitalStatus.critical;
      if (sugar >= 100) return VitalStatus.warning;
    } else {
      if (sugar >= 200) return VitalStatus.critical;
      if (sugar >= 140) return VitalStatus.warning;
    }
    return VitalStatus.normal;
  }
}
