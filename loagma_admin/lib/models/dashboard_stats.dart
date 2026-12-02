import 'application.dart';

class JobApplicationStat {
  final String jobId;
  final String title;
  final String department;
  final bool isActive;
  final int count;

  const JobApplicationStat({
    required this.jobId,
    required this.title,
    required this.department,
    required this.isActive,
    required this.count,
  });

  factory JobApplicationStat.fromJson(Map<String, dynamic> json) {
    return JobApplicationStat(
      jobId: (json['jobId'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      department: (json['department'] ?? '').toString(),
      isActive: json['isActive'] == null ? true : json['isActive'] == true,
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class StatusCountStat {
  final String status;
  final int count;

  const StatusCountStat({
    required this.status,
    required this.count,
  });

  factory StatusCountStat.fromJson(Map<String, dynamic> json) {
    return StatusCountStat(
      status: (json['status'] ?? '').toString(),
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class DashboardStats {
  final int totalApplications;
  final int newApplications;
  final int reviewingApplications;
  final int shortlistedApplications;
  final int interviewApplications;
  final int hiredApplications;
  final int rejectedApplications;
  final int totalJobs;
  final int activeJobs;
  final List<StatusCountStat> statusBreakdown;
  final List<JobApplicationStat> applicationsByJob;
  final List<Application> recentApplications;

  const DashboardStats({
    required this.totalApplications,
    required this.newApplications,
    required this.reviewingApplications,
    required this.shortlistedApplications,
    required this.interviewApplications,
    required this.hiredApplications,
    required this.rejectedApplications,
    required this.totalJobs,
    required this.activeJobs,
    required this.statusBreakdown,
    required this.applicationsByJob,
    required this.recentApplications,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    final rawBreakdown = json['statusBreakdown'] as List? ?? const [];
    final rawByJob = json['applicationsByJob'] as List? ?? const [];
    final rawRecent = json['recentApplications'] as List? ?? const [];

    return DashboardStats(
      totalApplications: (json['totalApplications'] as num?)?.toInt() ?? 0,
      newApplications: (json['newApplications'] as num?)?.toInt() ?? 0,
      reviewingApplications:
          (json['reviewingApplications'] as num?)?.toInt() ?? 0,
      shortlistedApplications:
          (json['shortlistedApplications'] as num?)?.toInt() ?? 0,
      interviewApplications:
          (json['interviewApplications'] as num?)?.toInt() ?? 0,
      hiredApplications: (json['hiredApplications'] as num?)?.toInt() ?? 0,
      rejectedApplications:
          (json['rejectedApplications'] as num?)?.toInt() ?? 0,
      totalJobs: (json['totalJobs'] as num?)?.toInt() ?? 0,
      activeJobs: (json['activeJobs'] as num?)?.toInt() ?? 0,
      statusBreakdown: rawBreakdown
          .whereType<Map<String, dynamic>>()
          .map(StatusCountStat.fromJson)
          .toList(),
      applicationsByJob: rawByJob
          .whereType<Map<String, dynamic>>()
          .map(JobApplicationStat.fromJson)
          .toList(),
      recentApplications: rawRecent
          .whereType<Map<String, dynamic>>()
          .map(Application.fromJson)
          .toList(),
    );
  }
}
