import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/application.dart';
import '../providers/application_provider.dart';
import '../providers/job_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/application_table.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/filter_dropdown.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/search_field.dart';
import '../widgets/submit_application_dialog.dart';

class ApplicationsScreen extends StatelessWidget {
  final ValueChanged<Application> onSelectApplication;

  const ApplicationsScreen({
    super.key,
    required this.onSelectApplication,
  });

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<ApplicationProvider>();
    final jobProvider = context.watch<JobProvider>();

    final jobOptions = <FilterOption>[
      const FilterOption(value: '', label: 'All Jobs'),
      ...jobProvider.jobs.map(
        (job) => FilterOption(value: job.id, label: job.title),
      ),
    ];

    final statusOptions = <FilterOption>[
      const FilterOption(value: '', label: 'All Stages'),
      ...jobProvider.allUniqueStages.map(
        (stage) => FilterOption(value: stage, label: stage),
      ),
    ];

    final tagOptions = <FilterOption>[
      const FilterOption(value: '', label: 'All Tags'),
      ...appProvider.availableTags.map(
        (tag) => FilterOption(value: tag, label: tag),
      ),
    ];

    final hasFilters = appProvider.searchQuery.isNotEmpty ||
        appProvider.statusFilter.isNotEmpty ||
        appProvider.jobIdFilter.isNotEmpty ||
        appProvider.tagFilter.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 960;
                  final searchWidget = SearchField(
                    initialValue: appProvider.searchQuery,
                    onChanged: appProvider.setSearch,
                  );

                  final jobDropdown = FilterDropdown(
                    label: 'Job Role',
                    value: appProvider.jobIdFilter,
                    options: jobOptions,
                    onChanged: appProvider.setJobFilter,
                  );

                  final statusDropdown = FilterDropdown(
                    label: 'Stage',
                    value: appProvider.statusFilter,
                    options: statusOptions,
                    onChanged: appProvider.setStatusFilter,
                  );

                  final tagDropdown = FilterDropdown(
                    label: 'Tag',
                    value: appProvider.tagFilter,
                    options: tagOptions,
                    onChanged: appProvider.setTagFilter,
                  );

                  final actionsRow = Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: appProvider.toggleSortOrder,
                        icon: Icon(
                          appProvider.sortOrder == 'desc'
                              ? Icons.south_rounded
                              : Icons.north_rounded,
                          size: 16,
                        ),
                        label: Text(
                          appProvider.sortOrder == 'desc'
                              ? 'Newest First'
                              : 'Oldest First',
                        ),
                      ),
                      if (hasFilters)
                        TextButton.icon(
                          onPressed: appProvider.clearFilters,
                          icon: const Icon(Icons.filter_alt_off_rounded, size: 17),
                          label: const Text('Clear Filters'),
                        ),
                      ElevatedButton.icon(
                        onPressed: () {
                          showDialog<bool>(
                            context: context,
                            builder: (_) => const SubmitApplicationDialog(),
                          );
                        },
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('New Application'),
                      ),
                    ],
                  );

                  if (isWide) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(flex: 4, child: searchWidget),
                            const SizedBox(width: 12),
                            Expanded(flex: 3, child: jobDropdown),
                            const SizedBox(width: 12),
                            Expanded(flex: 2, child: statusDropdown),
                            const SizedBox(width: 12),
                            Expanded(flex: 2, child: tagDropdown),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${appProvider.pagination.total} matching application(s)',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            actionsRow,
                          ],
                        ),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      searchWidget,
                      const SizedBox(height: 12),
                      jobDropdown,
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: statusDropdown),
                          const SizedBox(width: 12),
                          Expanded(child: tagDropdown),
                        ],
                      ),
                      const SizedBox(height: 12),
                      actionsRow,
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (appProvider.isLoadingList && appProvider.applications.isEmpty)
            const Card(
              child: LoadingIndicator(message: 'Loading applications...'),
            )
          else if (appProvider.listError != null &&
              appProvider.applications.isEmpty)
            Card(
              child: ErrorState(
                message: appProvider.listError!,
                onRetry: () => appProvider.fetchApplications(),
              ),
            )
          else if (appProvider.applications.isEmpty)
            Card(
              child: EmptyState(
                icon: Icons.inbox_outlined,
                title: 'No Applications Found',
                message: hasFilters
                    ? 'No candidates match your active search or filter criteria.'
                    : 'No job applications have been submitted yet.',
                actionLabel: hasFilters ? 'Clear Filters' : 'Refresh',
                onAction: hasFilters
                    ? appProvider.clearFilters
                    : () => appProvider.fetchApplications(),
              ),
            )
          else ...[
            if (appProvider.isLoadingList)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: LinearProgressIndicator(minHeight: 2.5),
              ),
            ApplicationTable(
              applications: appProvider.applications,
              onSelectApplication: onSelectApplication,
              sortDescending: appProvider.sortOrder == 'desc',
              onToggleSort: appProvider.toggleSortOrder,
            ),
            const SizedBox(height: 16),
            _PaginationFooter(
              page: appProvider.pagination.page,
              totalPages: appProvider.pagination.totalPages,
              total: appProvider.pagination.total,
              limit: appProvider.pagination.limit,
              onPageChanged: (newPage) =>
                  appProvider.fetchApplications(page: newPage),
            ),
          ],
        ],
      ),
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  final int page;
  final int totalPages;
  final int total;
  final int limit;
  final ValueChanged<int> onPageChanged;

  const _PaginationFooter({
    required this.page,
    required this.totalPages,
    required this.total,
    required this.limit,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final start = total == 0 ? 0 : ((page - 1) * limit) + 1;
    final end = (page * limit).clamp(0, total);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Showing $start–$end of $total applications',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton.icon(
                onPressed: page > 1 ? () => onPageChanged(page - 1) : null,
                icon: const Icon(Icons.chevron_left_rounded, size: 18),
                label: const Text('Previous'),
              ),
              const SizedBox(width: 10),
              Text(
                'Page $page of ${totalPages == 0 ? 1 : totalPages}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: page < totalPages
                    ? () => onPageChanged(page + 1)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded, size: 18),
                label: const Text('Next'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
