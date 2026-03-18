import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/vital_record_model.dart';
import '../../providers/vitals_provider.dart';
import '../../utils/snackbar_utils.dart';

class AddVitalScreen extends ConsumerStatefulWidget {
  const AddVitalScreen({super.key});

  @override
  ConsumerState<AddVitalScreen> createState() => _AddVitalScreenState();
}

class _AddVitalScreenState extends ConsumerState<AddVitalScreen> {
  final _formKey = GlobalKey<FormState>();
  VitalType _type = VitalType.bloodPressure;
  final _systolicCtrl  = TextEditingController();
  final _diastolicCtrl = TextEditingController();
  final _sugarCtrl     = TextEditingController();
  final _notesCtrl     = TextEditingController();
  SugarType _sugarType = SugarType.fasting;

  @override
  void dispose() {
    _systolicCtrl.dispose();
    _diastolicCtrl.dispose();
    _sugarCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final record = VitalRecord.create(
      type: _type,
      systolic:   _type == VitalType.bloodPressure ? int.parse(_systolicCtrl.text)  : null,
      diastolic:  _type == VitalType.bloodPressure ? int.parse(_diastolicCtrl.text) : null,
      sugarValue: _type == VitalType.bloodSugar    ? double.parse(_sugarCtrl.text)  : null,
      sugarType:  _type == VitalType.bloodSugar    ? _sugarType : null,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );

    await ref.read(vitalsNotifierProvider.notifier).addVital(record);

    if (mounted) {
      final s = ref.read(vitalsNotifierProvider);
      s.when(
        data: (_) {
          showSuccessSnackBar(context, 'Vital recorded!');
          Navigator.pop(context);
        },
        error: (e, _) => showErrorSnackBar(context, 'Could not save. Try again.'),
        loading: () {},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(vitalsNotifierProvider).isLoading;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Log Vital')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Type of reading',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Row(
                children: [
                  _TypeChip(
                    label: 'Blood Pressure',
                    icon: Icons.favorite_rounded,
                    selected: _type == VitalType.bloodPressure,
                    onTap: () => setState(() => _type = VitalType.bloodPressure),
                  ),
                  const SizedBox(width: 10),
                  _TypeChip(
                    label: 'Blood Sugar',
                    icon: Icons.water_drop_rounded,
                    selected: _type == VitalType.bloodSugar,
                    onTap: () => setState(() => _type = VitalType.bloodSugar),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (_type == VitalType.bloodPressure) ...[
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _systolicCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: 'Systolic', hintText: '120'),
                        validator: (v) => (v == null || v.isEmpty ||
                                int.tryParse(v) == null)
                            ? 'Required'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: TextFormField(
                        controller: _diastolicCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: 'Diastolic', hintText: '80'),
                        validator: (v) => (v == null || v.isEmpty ||
                                int.tryParse(v) == null)
                            ? 'Required'
                            : null,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                TextFormField(
                  controller: _sugarCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Sugar Level (mg/dL)',
                    hintText: '95',
                  ),
                  validator: (v) => (v == null || v.isEmpty ||
                          double.tryParse(v) == null)
                      ? 'Enter a valid value'
                      : null,
                ),
                const SizedBox(height: 16),
                Text('Measurement type',
                    style: Theme.of(context).textTheme.bodyMedium),
                ...SugarType.values.map(
                  (t) => RadioListTile<SugarType>(
                    title: Text(_sugarLabel(t),
                        style: const TextStyle(fontSize: 16)),
                    value: t,
                    groupValue: _sugarType,
                    onChanged: (v) => setState(() => _sugarType = v!),
                    contentPadding: EdgeInsets.zero,
                    activeColor: scheme.primary,
                  ),
                ),
              ],

              const SizedBox(height: 16),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  alignLabelWithHint: true,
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
                    : const Text('Save Record'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _sugarLabel(SugarType t) {
    switch (t) {
      case SugarType.fasting:  return 'Fasting';
      case SugarType.random:   return 'Random';
      case SugarType.postMeal: return 'Post Meal';
    }
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? color : Colors.grey.withOpacity(0.3),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon,
                  color: selected ? color : Colors.grey, size: 24),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? color : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
