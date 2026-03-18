import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/medication_model.dart';
import '../models/user_profile_model.dart';
import '../models/vital_record_model.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Isar? _isar;

  Isar get db {
    assert(_isar != null, 'DatabaseService not initialized. Call init() first.');
    return _isar!;
  }

  Future<void> init() async {
    if (_isar != null && _isar!.isOpen) return;

    final dir = await getApplicationDocumentsDirectory();

    _isar = await Isar.open(
      [
        UserProfileSchema,
        MedicationSchema,
        VitalRecordSchema,
      ],
      directory: dir.path,
      name: 'healthtrack',
    );

    debugPrint('[DB] Isar opened at ${dir.path}');
  }

  Future<void> close() async {
    await _isar?.close();
    _isar = null;
  }
}
