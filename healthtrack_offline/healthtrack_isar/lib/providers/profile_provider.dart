import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile_model.dart';
import '../services/database_service.dart';

// ── Profile stream ─────────────────────────────────────────────────────────
final profileProvider = StreamProvider<UserProfile?>((ref) {
  final db = DatabaseService.instance.db;
  return db.userProfiles.watchObject(1, fireImmediately: true);
});

// ── Has profile (for routing) ──────────────────────────────────────────────
final hasProfileProvider = FutureProvider<bool>((ref) async {
  final db = DatabaseService.instance.db;
  final profile = await db.userProfiles.get(1);
  return profile != null;
});

// ── Profile Notifier ───────────────────────────────────────────────────────
class ProfileNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> createProfile({
    required String name,
    required int age,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final db = DatabaseService.instance.db;
      final profile = UserProfile.create(name: name, age: age);
      await db.writeTxn(() => db.userProfiles.put(profile));
    });
  }

  Future<void> updateProfile({
    required String name,
    required int age,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final db = DatabaseService.instance.db;
      final profile = await db.userProfiles.get(1);
      if (profile != null) {
        profile.name = name;
        profile.age = age;
        await db.writeTxn(() => db.userProfiles.put(profile));
      }
    });
  }
}

final profileNotifierProvider =
    AsyncNotifierProvider<ProfileNotifier, void>(ProfileNotifier.new);
