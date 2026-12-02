import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/application.dart';
import '../providers/dashboard_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/dashboard_charts.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_badge.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onViewAllApplications;
  final ValueChanged<String> onFilterApplicationsByStatus;
  final ValueChanged<Application> onSelectApplication;

  const DashboardScreen({
    super.key,
    required this.onViewAllApplications,
    required this.onFilterApplicationsByStatus,
    required this.onSelectApplication,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();

    if (provider.isLoading && provider.stats == null) {
      return const LoadingIndicator(message: 'Loading hiring analytics...');
    }

    if (provider.error != null && provider.stats == null) {
      return ErrorState(
        title: 'Dashboard Unavailable',
        message: provider.error!,
        onRetry: () => provider.loadDashboard(),
      );
    }

    final stats = provider.stats;
    if (stats == null) {
      return EmptyState(
        icon: Icons.analytics_outlined,
        title: 'No Dashboard Data',
        message: 'Connect to the backend API to view hiring metrics.',
        actionLabel: 'Reload',
        onAction: () => provider.loadDashboard(),
      );
    }

    final kpiCards = [
      _KpiItem(
        label: 'Total Applications',
        value: stats.totalApplications,
        icon: Icons.layers_rounded,
        accent: AppColors.primary,
        bg: AppColors.primarySoft,
        subtitle: '${stats.activeJobs} active roles open',
        onTap: onViewAllApplications,
      ),
      _KpiItem(
        label: 'New (Applied)',
        value: stats.newApplications,
        icon: Icons.fiber_new_rounded,
        accent: const Color(0xFF1D4ED8),
        bg: const Color(0xFFEFF6FF),
        subtitle: 'Awaiting initial screen',
        onTap: () => onFilterApplicationsByStatus('Applied'),
      ),
      _KpiItem(
        label: 'Reviewing',
        value: stats.reviewingApplications,
        icon: Icons.manage_search_rounded,
        accent: AppColors.indigo,
        bg: AppColors.indigoSoft,
        subtitle: 'Under team evaluation',
        onTap: () => onFilterApplicationsByStatus('Reviewing'),
      ),
      _KpiItem(
        label: 'Shortlisted',
        value: stats.shortlistedApplications,
        icon: Icons.verified_outlined,
        accent: AppColors.teal,
        bg: AppColors.tealSoft,
        subtitle: 'Qualified for next step',
        onTap: () => onFilterApplicationsByStatus('Shortlisted'),
      ),
      _KpiItem(
        label: 'Interview',
        value: stats.interviewApplications,
        icon: Icons.groups_rounded,
        accent: AppColors.warning,
        bg: AppColors.warningSoft,
        subtitle: 'Active interview rounds',
        onTap: () => onFilterApplicationsByStatus('Interview'),
      ),
      _KpiItem(
        label: 'Hired',
        value: stats.hiredApplications,
        icon: Icons.check_circle_outline_rounded,
        accent: AppColors.success,
        bg: AppColors.successSoft,
        subtitle: 'Offers accepted',
        onTap: () => onFilterApplicationsByStatus('Hired'),
      ),
      _KpiItem(
        label: 'Rejected',
        value: stats.rejectedApplications,
        icon: Icons.cancel_outlined,
        accent: AppColors.danger,
        bg: AppColors.dangerSoft,
        subtitle: 'Closed applications',
        onTap: () => onFilterApplicationsByStatus('Rejected'),
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final crossAxisCount = width >= 1240
                  ? 4
                  : width >= 840
                      ? 3
                      : width >= 520
                          ? 2
                          : 1;
              const spacing = 14.0;
              final itemWidth =
                  (width - (crossAxisCount - 1) * spacing) / crossAxisCount;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: kpiCards.map((kpi) {
                  return SizedBox(
                    width: itemWidth,
                    child: StatCard(
                      label: kpi.label,
                      value: kpi.value,
                      icon: kpi.icon,
                      accentColor: kpi.accent,
                      backgroundColor: kpi.bg,
                      subtitle: kpi.subtitle,
                      onTap: kpi.onTap,
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 960) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: ApplicationsByJobChart(
                        items: stats.applicationsByJob,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 5,
                      child: StatusDistributionChart(
                        breakdown: stats.statusBreakdown,
                        totalApplications: stats.totalApplications,
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  ApplicationsByJobChart(items: stats.applicationsByJob),
                  const SizedBox(height: 16),
                  StatusDistributionChart(
                    breakdown: stats.statusBreakdown,
                    totalApplications: stats.totalApplications,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recent Applications',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Latest candidate submissions synced from MongoDB',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: onViewAllApplications,
                        icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                        label: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (stats.recentApplications.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          'No applications submitted yet.',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: stats.recentApplications.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final app = stats.recentApplications[index];
                        final dateStr = DateFormat('MMM d, h:mm a')
                            .format(app.createdAt.toLocal());

                        return InkWell(
                          onTap: () => onSelectApplication(app),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 6,
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 19,
                                  backgroundColor: AppColors.primarySoft,
                                  child: Text(
                                    app.applicant.name.isNotEmpty
                                        ? app.applicant.name[0].toUpperCase()
                                        : 'C',
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        app.applicant.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${app.job.title}  ·  ${app.applicant.email}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    StatusBadge(
                                      status: app.status,
                                      compact: true,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      dateStr,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textMuted,
                                      ),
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
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiItem {
  final String label;
  final int value;
  final IconData icon;
  final Color accent;
  final Color bg;
  final String subtitle;
  final VoidCallback onTap;

  const _KpiItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.bg,
    required this.subtitle,
    required this.onTap,
  });
}
