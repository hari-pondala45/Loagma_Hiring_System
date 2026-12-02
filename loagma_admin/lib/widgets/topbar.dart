import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class Topbar extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isCompact;
  final bool isBackendOnline;
  final VoidCallback? onMenuTap;
  final VoidCallback? onRefresh;
  final Widget? trailingAction;

  const Topbar({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isCompact,
    required this.isBackendOnline,
    this.onMenuTap,
    this.onRefresh,
    this.trailingAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: EdgeInsets.symmetric(horizontal: isCompact ? 16 : 28),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        children: [
          if (isCompact) ...[
            IconButton(
              onPressed: onMenuTap,
              icon: const Icon(Icons.menu_rounded),
              tooltip: 'Open navigation',
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (!isCompact) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          if (!isCompact) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isBackendOnline
                    ? AppColors.successSoft
                    : AppColors.dangerSoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isBackendOnline
                          ? AppColors.success
                          : AppColors.danger,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isBackendOnline ? 'API Connected' : 'API Disconnected',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isBackendOnline
                          ? const Color(0xFF15803D)
                          : const Color(0xFFB91C1C),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
          ],
          if (trailingAction != null) ...[
            trailingAction!,
            const SizedBox(width: 8),
          ],
          if (onRefresh != null)
            OutlinedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: Text(isCompact ? '' : 'Refresh'),
              style: isCompact
                  ? OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(10),
                      minimumSize: const Size(40, 40),
                    )
                  : null,
            ),
        ],
      ),
    );
  }
}
