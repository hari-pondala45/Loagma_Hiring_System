import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/job.dart';
import '../providers/dashboard_provider.dart';
import '../providers/job_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/job_form_dialog.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/status_badge.dart';

class JobsScreen extends StatelessWidget {
  final ValueChanged<String> onViewJobApplications;

  const JobsScreen({
    super.key,
    required this.onViewJobApplications,
  });

  Future<void> _toggleActive(BuildContext context, Job job) async {
    try {
      final jobProvider = context.read<JobProvider>();
      final dashProvider = context.read<DashboardProvider>();
      await jobProvider.toggleJobActive(job);
      await dashProvider.loadDashboard(silent: true);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            job.isActive
                ? 'Paused "${job.title}".'
                : 'Activated "${job.title}".',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _deleteJob(BuildContext context, Job job) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Delete Job Role'),
        content: Text(
          'Delete "${job.title}"? Jobs with existing applications cannot be deleted and should be paused instead.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      final jobProvider = context.read<JobProvider>();
      final dashProvider = context.read<DashboardProvider>();
      await jobProvider.deleteJob(job.id);
      await dashProvider.loadDashboard(silent: true);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Deleted "${job.title}".'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final jobProvider = context.watch<JobProvider>();

    if (jobProvider.isLoading && jobProvider.jobs.isEmpty) {
      return const LoadingIndicator(message: 'Loading open positions...');
    }

    if (jobProvider.error != null && jobProvider.jobs.isEmpty) {
      return ErrorState(
        title: 'Unable to Load Jobs',
        message: jobProvider.error!,
        onRetry: () => jobProvider.fetchJobs(),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Job Positions & Custom Pipelines',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Configure active job roles and tailor hiring stages per department.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () {
                  showDialog<bool>(
                    context: context,
                    builder: (_) => const JobFormDialog(),
                  );
                },
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Create Job'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (jobProvider.jobs.isEmpty)
            Card(
              child: EmptyState(
                icon: Icons.work_off_outlined,
                title: 'No Jobs Configured',
                message: 'Create your first job opening to start receiving applications.',
                actionLabel: 'Create Job',
                onAction: () {
                  showDialog<bool>(
                    context: context,
                    builder: (_) => const JobFormDialog(),
                  );
                },
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: jobProvider.jobs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final job = jobProvider.jobs[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        job.title,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: job.isActive
                                              ? AppColors.successSoft
                                              : AppColors.surfaceSubtle,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          job.isActive ? 'Active' : 'Paused',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: job.isActive
                                                ? const Color(0xFF15803D)
                                                : AppColors.textMuted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 14,
                                    runSpacing: 4,
                                    children: [
                                      _MetaLabel(
                                        icon: Icons.apartment_rounded,
                                        text: job.department,
                                      ),
                                      _MetaLabel(
                                        icon: Icons.schedule_rounded,
                                        text: job.employmentType,
                                      ),
                                      _MetaLabel(
                                        icon: Icons.location_on_outlined,
                                        text: job.location,
                                      ),
                                      _MetaLabel(
                                        icon: Icons.people_outline_rounded,
                                        text:
                                            '${job.applicationCount} applications',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: job.isActive,
                              onChanged: jobProvider.isMutating
                                  ? null
                                  : (_) => _toggleActive(context, job),
                            ),
                          ],
                        ),
                        if (job.description.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            job.description,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textSecondary,
                              height: 1.45,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        const Text(
                          'Configured Hiring Stages:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: job.stages
                              .map((stage) =>
                                  StatusBadge(status: stage, compact: true))
                              .toList(),
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => onViewJobApplications(job.id),
                              icon: const Icon(
                                Icons.people_alt_outlined,
                                size: 16,
                              ),
                              label: Text(
                                'View Applications (${job.applicationCount})',
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () {
                                    showDialog<bool>(
                                      context: context,
                                      builder: (_) =>
                                          JobFormDialog(existingJob: job),
                                    );
                                  },
                                  icon: const Icon(Icons.edit_outlined, size: 16),
                                  label: const Text('Edit & Stages'),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton.icon(
                                  onPressed: jobProvider.isMutating
                                      ? null
                                      : () => _deleteJob(context, job),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.danger,
                                    side: const BorderSide(
                                      color: Color(0xFFFECACA),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _MetaLabel extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaLabel({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12.5,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
