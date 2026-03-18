import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../models/medication_model.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

// ── Medications stream ─────────────────────────────────────────────────────
final medicationsProvider = StreamProvider<List<Medication>>((ref) {
  final db = DatabaseService.instance.db;
  return db.medications
      .where()
      .sortByMedicineName()
      .watch(fireImmediately: true);
});

// ── Medication Notifier ────────────────────────────────────────────────────
class MedicationNotifier extends AsyncNotifier<void> {
  Isar get _db => DatabaseService.instance.db;

  @override
  Future<void> build() async {}

  Future<void> addMedication({
    required String medicineName,
    required String dosage,
    required List<String> times,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final med = Medication.create(
        medicineName: medicineName,
        dosage: dosage,
        times: times,
      );

      await _db.writeTxn(() => _db.medications.put(med));

      await NotificationService.instance.scheduleMedicationReminders(
        medicationId: med.id.toString(),
        medicineName: medicineName,
        dosage: dosage,
        times: times,
      );
    });
  }

  Future<void> updateMedication(Medication med) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      // Cancel old notifications
      final old = await _db.medications.get(med.id);
      if (old != null) {
        await NotificationService.instance.cancelMedicationReminders(
          medicationId: old.id.toString(),
          timeCount: old.times.length,
        );
      }

      await _db.writeTxn(() => _db.medications.put(med));

      if (med.isActive) {
        await NotificationService.instance.scheduleMedicationReminders(
          medicationId: med.id.toString(),
          medicineName: med.medicineName,
          dosage: med.dosage,
          times: med.times,
        );
      }
    });
  }

  Future<void> toggleActive(Medication med) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      med.isActive = !med.isActive;
      await _db.writeTxn(() => _db.medications.put(med));

      if (!med.isActive) {
        await NotificationService.instance.cancelMedicationReminders(
          medicationId: med.id.toString(),
          timeCount: med.times.length,
        );
      } else {
        await NotificationService.instance.scheduleMedicationReminders(
          medicationId: med.id.toString(),
          medicineName: med.medicineName,
          dosage: med.dosage,
          times: med.times,
        );
      }
    });
  }

  Future<void> deleteMedication(Medication med) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await NotificationService.instance.cancelMedicationReminders(
        medicationId: med.id.toString(),
        timeCount: med.times.length,
      );
      await _db.writeTxn(() => _db.medications.delete(med.id));
    });
  }
}

final medicationNotifierProvider =
    AsyncNotifierProvider<MedicationNotifier, void>(MedicationNotifier.new);
