import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/vital_record_model.dart';
import '../../providers/vitals_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/snackbar_utils.dart';
import 'add_vital_screen.dart';

class VitalsHistoryScreen extends ConsumerWidget {
  const VitalsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vitalsAsync = ref.watch(vitalsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Vitals History')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddVitalScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Log Vital', style: TextStyle(fontSize: 15)),
      ),
      body: vitalsAsync.when(
        data: (vitals) {
          if (vitals.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.monitor_heart_outlined,
                      size: 80,
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.2)),
                  const SizedBox(height: 16),
                  Text('No vitals recorded yet',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Tap the button below to log your first reading',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: vitals.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) =>
                _VitalCard(record: vitals[i], ref: ref),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) {
          showErrorSnackBar(context, 'Could not load vitals.');
          return const Center(child: Text('Something went wrong'));
        },
      ),
    );
  }
}

class _VitalCard extends StatelessWidget {
  const _VitalCard({required this.record, required this.ref});
  final VitalRecord record;
  final WidgetRef ref;

  Color get _statusColor {
    switch (record.status) {
      case VitalStatus.normal:   return AppColors.statusNormal;
      case VitalStatus.warning:  return AppColors.statusWarning;
      case VitalStatus.critical: return AppColors.statusCritical;
    }
  }

  String get _statusLabel {
    switch (record.status) {
      case VitalStatus.normal:   return 'Normal';
      case VitalStatus.warning:  return 'Warning';
      case VitalStatus.critical: return 'Critical';
    }
  }

  String get _valueText {
    if (record.type == VitalType.bloodPressure) {
      return '${record.systolic} / ${record.diastolic} mmHg';
    }
    return '${record.sugarValue?.toStringAsFixed(1)} mg/dL';
  }

  String get _typeLabel {
    if (record.type == VitalType.bloodPressure) return 'Blood Pressure';
    final sub = record.sugarType?.name ?? 'random';
    return 'Blood Sugar (${sub[0].toUpperCase()}${sub.substring(1)})';
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor;

    return Dismissible(
      key: Key(record.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline_rounded,
            color: Colors.red.shade400, size: 26),
      ),
      confirmDismiss: (_) => showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Delete Record'),
          content: const Text('Remove this vital record?',
              style: TextStyle(fontSize: 16)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel')),
            TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete',
                    style: TextStyle(color: Colors.red))),
          ],
        ),
      ),
      onDismissed: (_) async {
        await ref
            .read(vitalsNotifierProvider.notifier)
            .deleteVital(record.id);
      },
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 54,
                decoration: BoxDecoration(
                    color: color, borderRadius: BorderRadius.circular(4)),
              ),
              const SizedBox(width: 14),
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  record.type == VitalType.bloodPressure
                      ? Icons.favorite_rounded
                      : Icons.water_drop_rounded,
                  color: color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_typeLabel,
                        style: TextStyle(
                            fontSize: 12, color: color.withOpacity(0.8))),
                    const SizedBox(height: 3),
                    Text(_valueText,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Text(
                      DateFormat('MMM d, yyyy · h:mm a')
                          .format(record.timestamp),
                      style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).textTheme.bodySmall?.color),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _statusLabel,
                  style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
