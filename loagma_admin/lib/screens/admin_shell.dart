import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/application.dart';
import '../providers/application_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/job_provider.dart';
import '../widgets/sidebar.dart';
import '../widgets/topbar.dart';
import 'applications_screen.dart';
import 'candidate_details_screen.dart';
import 'dashboard_screen.dart';
import 'jobs_screen.dart';
import 'settings_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  AdminNavSection _currentSection = AdminNavSection.dashboard;
  String? _selectedApplicationId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshAll();
    });
  }

  Future<void> _refreshAll() async {
    final dash = context.read<DashboardProvider>();
    final apps = context.read<ApplicationProvider>();
    final jobs = context.read<JobProvider>();

    await Future.wait([
      dash.loadDashboard(),
      jobs.fetchJobs(),
      apps.fetchApplications(),
    ]);
  }

  void _selectSection(AdminNavSection section) {
    setState(() {
      _currentSection = section;
      _selectedApplicationId = null;
    });
    if (_scaffoldKey.currentState?.isDrawerOpen == true) {
      Navigator.of(context).pop();
    }
  }

  void _openApplicationDetails(Application application) {
    setState(() {
      _selectedApplicationId = application.id;
    });
  }

  Future<void> _jumpToApplicationsWithStatus(String status) async {
    final appProvider = context.read<ApplicationProvider>();
    setState(() {
      _currentSection = AdminNavSection.applications;
      _selectedApplicationId = null;
    });
    await appProvider.clearFilters();
    await appProvider.setStatusFilter(status);
  }

  Future<void> _jumpToApplicationsWithJob(String jobId) async {
    final appProvider = context.read<ApplicationProvider>();
    setState(() {
      _currentSection = AdminNavSection.applications;
      _selectedApplicationId = null;
    });
    await appProvider.clearFilters();
    await appProvider.setJobFilter(jobId);
  }

  String _pageTitle() {
    if (_selectedApplicationId != null) return 'Candidate Profile';
    switch (_currentSection) {
      case AdminNavSection.dashboard:
        return 'Hiring Overview';
      case AdminNavSection.applications:
        return 'Applications';
      case AdminNavSection.jobs:
        return 'Jobs & Pipelines';
      case AdminNavSection.settings:
        return 'Settings';
    }
  }

  String _pageSubtitle() {
    if (_selectedApplicationId != null) {
      return 'Review resume, transition hiring stage, and collaborate via internal notes';
    }
    switch (_currentSection) {
      case AdminNavSection.dashboard:
        return 'Real-time hiring funnel metrics across all Loagma roles';
      case AdminNavSection.applications:
        return 'Search, filter, sort, and review incoming applications';
      case AdminNavSection.jobs:
        return 'Manage open roles and job-specific hiring workflows';
      case AdminNavSection.settings:
        return 'System configuration and active demo admin identity';
    }
  }

  Future<void> _handleCurrentRefresh() async {
    if (_selectedApplicationId != null) {
      await context
          .read<ApplicationProvider>()
          .fetchApplicationDetail(_selectedApplicationId!);
      return;
    }

    switch (_currentSection) {
      case AdminNavSection.dashboard:
        await _refreshAll();
        break;
      case AdminNavSection.applications:
        await Future.wait([
          context.read<ApplicationProvider>().fetchApplications(),
          context.read<JobProvider>().fetchJobs(silent: true),
        ]);
        break;
      case AdminNavSection.jobs:
        await context.read<JobProvider>().fetchJobs();
        break;
      case AdminNavSection.settings:
        await context.read<DashboardProvider>().loadDashboard();
        break;
    }
  }

  Widget _buildContent() {
    if (_selectedApplicationId != null) {
      return CandidateDetailsScreen(
        key: ValueKey(_selectedApplicationId),
        applicationId: _selectedApplicationId!,
        onBack: () {
          setState(() {
            _selectedApplicationId = null;
          });
        },
      );
    }

    switch (_currentSection) {
      case AdminNavSection.dashboard:
        return DashboardScreen(
          onViewAllApplications: () =>
              _selectSection(AdminNavSection.applications),
          onFilterApplicationsByStatus: _jumpToApplicationsWithStatus,
          onSelectApplication: _openApplicationDetails,
        );
      case AdminNavSection.applications:
        return ApplicationsScreen(
          onSelectApplication: _openApplicationDetails,
        );
      case AdminNavSection.jobs:
        return JobsScreen(
          onViewJobApplications: _jumpToApplicationsWithJob,
        );
      case AdminNavSection.settings:
        return const SettingsScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashProvider = context.watch<DashboardProvider>();
    final jobProvider = context.watch<JobProvider>();
    final isCompact = MediaQuery.of(context).size.width < 1024;

    final sidebarWidget = Sidebar(
      currentSection: _currentSection,
      onSelectSection: _selectSection,
      adminProfile: dashProvider.adminProfile,
      totalApplicationsCount: dashProvider.stats?.totalApplications,
      activeJobsCount: jobProvider.activeJobs.length,
    );

    return Scaffold(
      key: _scaffoldKey,
      drawer: isCompact ? Drawer(width: 256, child: sidebarWidget) : null,
      body: Row(
        children: [
          if (!isCompact) sidebarWidget,
          Expanded(
            child: Column(
              children: [
                Topbar(
                  title: _pageTitle(),
                  subtitle: _pageSubtitle(),
                  isCompact: isCompact,
                  isBackendOnline: dashProvider.isBackendOnline,
                  onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                  onRefresh: _handleCurrentRefresh,
                ),
                Expanded(
                  child: _buildContent(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
