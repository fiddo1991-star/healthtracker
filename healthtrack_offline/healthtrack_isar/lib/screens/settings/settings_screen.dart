import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/profile_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/snackbar_utils.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);
    final profile = ref.watch(profileProvider).valueOrNull;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── Profile Card ───────────────────────────────────────────
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: scheme.primary.withOpacity(0.15),
                    child: Text(
                      profile?.name.isNotEmpty == true
                          ? profile!.name[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile?.name ?? '—', style: textTheme.titleLarge),
                        if (profile != null)
                          Text('Age ${profile.age}', style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => _editProfile(context, ref, profile),
                    child: const Text('Edit'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),

          // ── Theme Picker ───────────────────────────────────────────
          Text('Appearance', style: textTheme.titleLarge),
          const SizedBox(height: 6),
          Text('Choose your preferred theme', style: textTheme.bodySmall),
          const SizedBox(height: 16),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.55,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: AppThemeId.values.length,
            itemBuilder: (context, i) {
              final id = AppThemeId.values[i];
              final isSelected = id == currentTheme;
              final accentColor = AppTheme.accent(id);
              final bgColor = AppTheme.previewBg(id);

              return GestureDetector(
                onTap: () => ref.read(themeProvider.notifier).setTheme(id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? accentColor
                          : accentColor.withOpacity(0.2),
                      width: isSelected ? 2.5 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: accentColor.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            )
                          ]
                        : [],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: accentColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: isSelected
                                  ? const Icon(Icons.check_rounded,
                                      color: Colors.white, size: 16)
                                  : null,
                            ),
                            const Spacer(),
                            if (isSelected)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: accentColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Active',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: accentColor,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(AppTheme.emoji(id),
                                    style: const TextStyle(fontSize: 14)),
                                const SizedBox(width: 5),
                                Text(
                                  AppTheme.label(id),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? accentColor
                                        : Colors.white.withOpacity(0.85),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppTheme.description(id),
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white.withOpacity(0.35),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 32),

          // ── About ──────────────────────────────────────────────────
          Text('About', style: textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                _InfoTile(
                  icon: Icons.storage_rounded,
                  label: 'Storage',
                  value: 'On-device only',
                ),
                Divider(height: 1, color: Theme.of(context).dividerColor),
                _InfoTile(
                  icon: Icons.wifi_off_rounded,
                  label: 'Internet',
                  value: 'Not required',
                ),
                Divider(height: 1, color: Theme.of(context).dividerColor),
                _InfoTile(
                  icon: Icons.info_outline_rounded,
                  label: 'Version',
                  value: '1.0.0',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _editProfile(
    BuildContext context,
    WidgetRef ref,
    dynamic profile,
  ) {
    final nameCtrl = TextEditingController(text: profile?.name ?? '');
    final ageCtrl =
        TextEditingController(text: profile?.age.toString() ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit Profile',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            TextFormField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Name'),
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: ageCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Age'),
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                final age = int.tryParse(ageCtrl.text.trim());
                if (nameCtrl.text.trim().isEmpty || age == null) return;
                await ref.read(profileNotifierProvider.notifier).updateProfile(
                      name: nameCtrl.text.trim(),
                      age: age,
                    );
                if (context.mounted) {
                  Navigator.pop(context);
                  showSuccessSnackBar(context, 'Profile updated!');
                }
              },
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon,
          color: Theme.of(context).colorScheme.primary, size: 20),
      title: Text(label, style: const TextStyle(fontSize: 15)),
      trailing: Text(value,
          style: Theme.of(context).textTheme.bodySmall),
    );
  }
}
