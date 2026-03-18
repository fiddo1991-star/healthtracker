import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/profile_provider.dart';
import '../../utils/snackbar_utils.dart';

class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    await ref.read(profileNotifierProvider.notifier).createProfile(
          name: _nameCtrl.text.trim(),
          age: int.parse(_ageCtrl.text.trim()),
        );

    if (mounted) {
      final s = ref.read(profileNotifierProvider);
      s.whenOrNull(
        error: (e, _) =>
            showErrorSnackBar(context, 'Could not save profile. Try again.'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isLoading = ref.watch(profileNotifierProvider).isLoading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero icon
                  Center(
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: scheme.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: scheme.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Icon(
                        Icons.favorite_rounded,
                        color: scheme.primary,
                        size: 44,
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),

                  Text('Welcome to\nHealthTrack',
                      style: textTheme.displayLarge?.copyWith(height: 1.2)),
                  const SizedBox(height: 10),
                  Text(
                    'Tell us a little about yourself to get started.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 40),

                  // Name
                  TextFormField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    style: textTheme.bodyLarge,
                    decoration: const InputDecoration(
                      labelText: 'Your Name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                      hintText: 'e.g. Ahmed',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Please enter your name' : null,
                  ),
                  const SizedBox(height: 16),

                  // Age
                  TextFormField(
                    controller: _ageCtrl,
                    keyboardType: TextInputType.number,
                    style: textTheme.bodyLarge,
                    decoration: const InputDecoration(
                      labelText: 'Your Age',
                      prefixIcon: Icon(Icons.cake_outlined),
                      hintText: 'e.g. 65',
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Please enter your age';
                      final age = int.tryParse(v);
                      if (age == null || age < 1 || age > 120) {
                        return 'Enter a valid age';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 40),

                  ElevatedButton(
                    onPressed: isLoading ? null : _submit,
                    child: isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Get Started'),
                  ),

                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      'Your data stays on your device only.\nNo account or internet required.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(height: 1.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
