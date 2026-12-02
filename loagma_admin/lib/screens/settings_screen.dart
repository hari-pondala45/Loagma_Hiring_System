import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../providers/dashboard_provider.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dashProvider = context.watch<DashboardProvider>();
    final admin = dashProvider.adminProfile;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Demo Admin Profile',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Authentication is intentionally skipped per take-home scope. Stage changes and internal notes are attributed to this predefined hiring team member.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _RowItem(
                      label: 'Name',
                      value: admin?.name ?? 'Arnav Mehta',
                    ),
                    const Divider(height: 22),
                    _RowItem(
                      label: 'Email',
                      value: admin?.email ?? 'arnav.hiring@loagma.demo',
                    ),
                    const Divider(height: 22),
                    _RowItem(
                      label: 'Role',
                      value: admin?.role ?? 'Hiring Lead',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'API & System Configuration',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _RowItem(
                      label: 'Backend Base URL',
                      value: AppConfig.apiBaseUrl,
                    ),
                    const Divider(height: 22),
                    _RowItem(
                      label: 'Connection Status',
                      value: dashProvider.isBackendOnline
                          ? 'Connected to Express + MongoDB'
                          : 'Offline',
                    ),
                    const Divider(height: 22),
                    const _RowItem(
                      label: 'Supported Resume Formats',
                      value: 'PDF, DOC, DOCX (max 5 MB)',
                    ),
                    const Divider(height: 22),
                    const _RowItem(
                      label: 'Email Notifications',
                      value: 'Simulated in backend console logs (no SMTP)',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  final String label;
  final String value;

  const _RowItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 190,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: SelectableText(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
