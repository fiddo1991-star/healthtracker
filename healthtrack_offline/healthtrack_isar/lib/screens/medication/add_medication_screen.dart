import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/medication_provider.dart';
import '../../utils/snackbar_utils.dart';

class AddMedicationScreen extends ConsumerStatefulWidget {
  const AddMedicationScreen({super.key});

  @override
  ConsumerState<AddMedicationScreen> createState() =>
      _AddMedicationScreenState();
}

class _AddMedicationScreenState extends ConsumerState<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl   = TextEditingController();
  final _dosageCtrl = TextEditingController();
  final List<String> _times = [];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dosageCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null) return;
    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    if (!_times.contains(formatted)) {
      setState(() => _times
        ..add(formatted)
        ..sort());
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_times.isEmpty) {
      showErrorSnackBar(context, 'Please add at least one reminder time.');
      return;
    }

    await ref.read(medicationNotifierProvider.notifier).addMedication(
          medicineName: _nameCtrl.text.trim(),
          dosage: _dosageCtrl.text.trim(),
          times: _times,
        );

    if (mounted) {
      final s = ref.read(medicationNotifierProvider);
      s.when(
        data: (_) {
          showSuccessSnackBar(context, 'Medication added & reminders set!');
          Navigator.pop(context);
        },
        error: (e, _) =>
            showErrorSnackBar(context, 'Could not save. Try again.'),
        loading: () {},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(medicationNotifierProvider).isLoading;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Add Medication')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Medicine Name',
                  prefixIcon: Icon(Icons.medication_outlined),
                  hintText: 'e.g. Metformin',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter medicine name'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _dosageCtrl,
                decoration: const InputDecoration(
                  labelText: 'Dosage',
                  prefixIcon: Icon(Icons.scale_outlined),
                  hintText: 'e.g. 500mg',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter dosage' : null,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Reminder Times',
                      style: Theme.of(context).textTheme.titleLarge),
                  TextButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.add_alarm_rounded),
                    label: const Text('Add Time'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_times.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: scheme.primary.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: scheme.primary.withOpacity(0.15)),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.alarm_outlined,
                          size: 36,
                          color: scheme.primary.withOpacity(0.3)),
                      const SizedBox(height: 8),
                      Text('No times added yet',
                          style: TextStyle(
                              fontSize: 15,
                              color: scheme.primary.withOpacity(0.4))),
                    ],
                  ),
                )
              else
                ...List.generate(
                  _times.length,
                  (i) => _TimeRow(
                    time: _times[i],
                    onRemove: () => setState(() => _times.removeAt(i)),
                  ),
                ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: isLoading ? null : _submit,
                child: isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Save & Set Reminders'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({required this.time, required this.onRemove});
  final String time;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.access_time_rounded, color: color, size: 20),
          const SizedBox(width: 12),
          Text(time,
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: color)),
          const Spacer(),
          GestureDetector(
            onTap: onRemove,
            child: Icon(Icons.close_rounded,
                color: Colors.grey.shade500, size: 20),
          ),
        ],
      ),
    );
  }
}
