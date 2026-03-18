import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/profile_provider.dart';
import '../../providers/vitals_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/snackbar_utils.dart';
import '../vitals/add_vital_screen.dart';
import '../medication/medication_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final weeklyAsync = ref.watch(weeklyReportProvider);
    final monthlyAsync = ref.watch(monthlyReportProvider);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('EEEE, MMM d').format(DateTime.now()),
              style: textTheme.bodySmall,
            ),
            Text(
              'Hello, ${profile?.name.split(' ').first ?? ''}! 👋',
              style: textTheme.headlineMedium,
            ),
          ],
        ),
        toolbarHeight: 72,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(weeklyReportProvider);
          ref.invalidate(monthlyReportProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            // ── Quick actions ───────────────────────────────────────
            Row(
              children: [
                _QuickCard(
                  label: 'Log Vitals',
                  icon: Icons.favorite_rounded,
                  color: AppColors.statusCritical,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AddVitalScreen())),
                ),
                const SizedBox(width: 12),
                _QuickCard(
                  label: 'Medicines',
                  icon: Icons.medication_rounded,
                  color: scheme.primary,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const MedicationScreen())),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Weekly Report ───────────────────────────────────────
            Text('Last 7 Days', style: textTheme.titleLarge),
            const SizedBox(height: 10),
            weeklyAsync.when(
              data: (r) => _ReportCard(report: r, label: '7-day'),
              loading: () => const _SkeletonCard(),
              error: (e, _) {
                showErrorSnackBar(context, 'Could not load weekly report.');
                return const _SkeletonCard();
              },
            ),
            const SizedBox(height: 20),

            // ── Monthly Report ──────────────────────────────────────
            Text('Last 30 Days', style: textTheme.titleLarge),
            const SizedBox(height: 10),
            monthlyAsync.when(
              data: (r) => _ReportCard(report: r, label: '30-day'),
              loading: () => const _SkeletonCard(),
              error: (e, _) {
                showErrorSnackBar(context, 'Could not load monthly report.');
                return const _SkeletonCard();
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Quick Card ─────────────────────────────────────────────────────────────
class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Report Card ────────────────────────────────────────────────────────────
class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report, required this.label});
  final ReportData report;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (!report.hasData) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(Icons.info_outline_rounded,
                  color: Theme.of(context).textTheme.bodySmall?.color, size: 24),
              const SizedBox(width: 14),
              Text('No data yet for the last $label',
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            if (report.avgSystolic != null)
              _StatRow(
                icon: Icons.favorite_rounded,
                color: AppColors.statusCritical,
                label: 'Blood Pressure',
                value:
                    '${report.avgSystolic!.toStringAsFixed(0)} / ${report.avgDiastolic!.toStringAsFixed(0)} mmHg',
              ),
            if (report.avgSystolic != null && report.avgSugar != null)
              Divider(height: 20, color: scheme.outlineVariant),
            if (report.avgSugar != null)
              _StatRow(
                icon: Icons.water_drop_rounded,
                color: scheme.primary,
                label: 'Blood Sugar',
                value: '${report.avgSugar!.toStringAsFixed(1)} mg/dL',
              ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text(value,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Container(
                height: 16,
                decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(8))),
            const SizedBox(height: 10),
            Container(
                width: 180,
                height: 16,
                decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(8))),
          ],
        ),
      ),
    );
  }
}
