import 'package:isar/isar.dart';

part 'user_profile_model.g.dart';

@collection
class UserProfile {
  Id id = 1; // Always ID=1, single user

  late String name;
  late int age;
  late DateTime createdAt;

  UserProfile();

  UserProfile.create({
    required this.name,
    required this.age,
  }) : createdAt = DateTime.now();
}
