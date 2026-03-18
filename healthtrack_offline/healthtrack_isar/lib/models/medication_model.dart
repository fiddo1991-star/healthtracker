import 'package:isar/isar.dart';

part 'medication_model.g.dart';

@collection
class Medication {
  Id id = Isar.autoIncrement;

  late String medicineName;
  late String dosage;
  late List<String> times; // "HH:mm" format
  late bool isActive;

  Medication();

  Medication.create({
    required this.medicineName,
    required this.dosage,
    required this.times,
    this.isActive = true,
  });
}
