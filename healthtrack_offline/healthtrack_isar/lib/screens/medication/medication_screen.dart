import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/medication_model.dart';
import '../../providers/medication_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/snackbar_utils.dart';
import 'add_medication_screen.dart';

class MedicationScreen extends ConsumerWidget {
  const MedicationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medsAsync = ref.watch(medicationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Medicine Cabinet')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddMedicationScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Medicine', style: TextStyle(fontSize: 15)),
      ),
      body: medsAsync.when(
        data: (meds) {
          if (meds.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.medication_outlined,
                      size: 80,
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.2)),
                  const SizedBox(height: 16),
                  Text('No medications added',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Tap + to add your first medication',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: meds.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _MedCard(med: meds[i]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) {
          showErrorSnackBar(context, 'Could not load medications.');
          return const Center(child: Text('Something went wrong'));
        },
      ),
    );
  }
}

class _MedCard extends ConsumerWidget {
  const _MedCard({required this.med});
  final Medication med;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.medication_rounded,
                      color: scheme.primary, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(med.medicineName,
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(med.dosage,
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Switch(
                  value: med.isActive,
                  onChanged: (_) => ref
                      .read(medicationNotifierProvider.notifier)
                      .toggleActive(med),
                  activeColor: AppColors.statusNormal,
                ),
              ],
            ),
            if (med.times.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: med.times
                    .map((t) => _TimeTag(time: t, active: med.isActive))
                    .toList(),
              ),
            ],
            if (!med.isActive) ...[
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('Reminders paused',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade500)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TimeTag extends StatelessWidget {
  const _TimeTag({required this.time, required this.active});
  final String time;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: active ? color.withOpacity(0.1) : Colors.grey.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: active ? color.withOpacity(0.3) : Colors.grey.withOpacity(0.15),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.alarm_rounded,
              size: 13, color: active ? color : Colors.grey),
          const SizedBox(width: 5),
          Text(
            time,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: active ? color : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
