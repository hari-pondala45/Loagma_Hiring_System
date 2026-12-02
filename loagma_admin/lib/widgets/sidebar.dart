import 'package:flutter/material.dart';
import '../models/admin_profile.dart';
import '../theme/app_theme.dart';

enum AdminNavSection {
  dashboard,
  applications,
  jobs,
  settings,
}

class Sidebar extends StatelessWidget {
  final AdminNavSection currentSection;
  final ValueChanged<AdminNavSection> onSelectSection;
  final AdminProfile? adminProfile;
  final int? totalApplicationsCount;
  final int? activeJobsCount;

  const Sidebar({
    super.key,
    required this.currentSection,
    required this.onSelectSection,
    this.adminProfile,
    this.totalApplicationsCount,
    this.activeJobsCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 256,
      color: AppColors.sidebarBg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'L',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LOAGMA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Hiring Management',
                          style: TextStyle(
                            color: AppColors.sidebarMuted,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Divider(color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Text(
                'WORKSPACE',
                style: TextStyle(
                  color: AppColors.sidebarMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ),
            _NavItem(
              icon: Icons.dashboard_rounded,
              label: 'Dashboard',
              selected: currentSection == AdminNavSection.dashboard,
              onTap: () => onSelectSection(AdminNavSection.dashboard),
            ),
            _NavItem(
              icon: Icons.people_alt_rounded,
              label: 'Applications',
              badgeCount: totalApplicationsCount,
              selected: currentSection == AdminNavSection.applications,
              onTap: () => onSelectSection(AdminNavSection.applications),
            ),
            _NavItem(
              icon: Icons.work_outline_rounded,
              label: 'Jobs',
              badgeCount: activeJobsCount,
              selected: currentSection == AdminNavSection.jobs,
              onTap: () => onSelectSection(AdminNavSection.jobs),
            ),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Text(
                'SYSTEM',
                style: TextStyle(
                  color: AppColors.sidebarMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ),
            _NavItem(
              icon: Icons.settings_outlined,
              label: 'Settings',
              selected: currentSection == AdminNavSection.settings,
              onTap: () => onSelectSection(AdminNavSection.settings),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.sidebarSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.sidebarActive.withValues(alpha: 0.2),
                      child: Text(
                        (adminProfile?.name.isNotEmpty == true
                                ? adminProfile!.name[0]
                                : 'A')
                            .toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFF93C5FD),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            adminProfile?.name ?? 'Arnav Mehta',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${adminProfile?.role ?? 'Hiring Lead'} · Demo',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.sidebarMuted,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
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

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final int? badgeCount;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: selected ? AppColors.sidebarActive : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          hoverColor: selected
              ? AppColors.sidebarActive
              : AppColors.sidebarSurface.withValues(alpha: 0.8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: selected ? Colors.white : AppColors.sidebarText,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: selected ? Colors.white : AppColors.sidebarText,
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (badgeCount != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: selected
                          ? Colors.white.withValues(alpha: 0.22)
                          : AppColors.sidebarSurface,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badgeCount.toString(),
                      style: TextStyle(
                        color: selected ? Colors.white : AppColors.sidebarText,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
