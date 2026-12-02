import 'applicant.dart';
import 'job.dart';

class ApplicationHistoryItem {
  final String id;
  final String? fromStatus;
  final String toStatus;
  final String changedByName;
  final String changedByRole;
  final String note;
  final DateTime createdAt;

  const ApplicationHistoryItem({
    required this.id,
    required this.fromStatus,
    required this.toStatus,
    required this.changedByName,
    required this.changedByRole,
    required this.note,
    required this.createdAt,
  });

  factory ApplicationHistoryItem.fromJson(Map<String, dynamic> json) {
    final changedBy = json['changedBy'];
    String name = 'Hiring Admin';
    String role = 'Hiring Lead';
    if (changedBy is Map<String, dynamic>) {
      name = (changedBy['name'] ?? name).toString();
      role = (changedBy['role'] ?? role).toString();
    }

    return ApplicationHistoryItem(
      id: (json['_id'] ?? '').toString(),
      fromStatus: json['fromStatus']?.toString(),
      toStatus: (json['toStatus'] ?? '').toString(),
      changedByName: name,
      changedByRole: role,
      note: (json['note'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}

class ApplicationNote {
  final String id;
  final String content;
  final String authorName;
  final String authorRole;
  final DateTime createdAt;

  const ApplicationNote({
    required this.id,
    required this.content,
    required this.authorName,
    required this.authorRole,
    required this.createdAt,
  });

  factory ApplicationNote.fromJson(Map<String, dynamic> json) {
    final admin = json['adminId'];
    String name = 'Hiring Admin';
    String role = 'Hiring Lead';
    if (admin is Map<String, dynamic>) {
      name = (admin['name'] ?? name).toString();
      role = (admin['role'] ?? role).toString();
    }

    return ApplicationNote(
      id: (json['_id'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      authorName: name,
      authorRole: role,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}

class PaginationMeta {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const PaginationMeta({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 10,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
    );
  }
}

class Application {
  final String id;
  final Applicant applicant;
  final Job job;
  final String resumeUrl;
  final String resumeFileName;
  final String resumeOriginalName;
  final String resumeMimeType;
  final int resumeSize;
  final String coverLetter;
  final String status;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ApplicationHistoryItem> history;
  final List<ApplicationNote> notes;

  const Application({
    required this.id,
    required this.applicant,
    required this.job,
    required this.resumeUrl,
    required this.resumeFileName,
    required this.resumeOriginalName,
    required this.resumeMimeType,
    required this.resumeSize,
    required this.coverLetter,
    required this.status,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    this.history = const [],
    this.notes = const [],
  });

  bool get isPdf =>
      resumeMimeType.toLowerCase().contains('pdf') ||
      resumeOriginalName.toLowerCase().endsWith('.pdf');

  String get formattedResumeSize {
    if (resumeSize <= 0) return 'Unknown size';
    if (resumeSize < 1024) return '$resumeSize B';
    if (resumeSize < 1024 * 1024) {
      return '${(resumeSize / 1024).toStringAsFixed(1)} KB';
    }
    return '${(resumeSize / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  factory Application.fromJson(Map<String, dynamic> json) {
    final applicantJson = json['applicant'] ?? json['applicantId'];
    final jobJson = json['job'] ?? json['jobId'];

    final rawTags = json['tags'];
    final parsedTags = rawTags is List
        ? rawTags.map((e) => e.toString()).toList()
        : <String>[];

    final rawHistory = json['history'];
    final parsedHistory = rawHistory is List
        ? rawHistory
            .whereType<Map<String, dynamic>>()
            .map(ApplicationHistoryItem.fromJson)
            .toList()
        : <ApplicationHistoryItem>[];

    final rawNotes = json['notes'];
    final parsedNotes = rawNotes is List
        ? rawNotes
            .whereType<Map<String, dynamic>>()
            .map(ApplicationNote.fromJson)
            .toList()
        : <ApplicationNote>[];

    return Application(
      id: (json['_id'] ?? '').toString(),
      applicant: applicantJson is Map<String, dynamic>
          ? Applicant.fromJson(applicantJson)
          : const Applicant(id: '', name: 'Unknown', email: '', phone: ''),
      job: jobJson is Map<String, dynamic>
          ? Job.fromJson(jobJson)
          : const Job(
              id: '',
              title: 'Unknown Job',
              department: '',
              description: '',
              employmentType: 'Full-time',
              location: '',
              isActive: true,
              stages: [
                'Applied',
                'Reviewing',
                'Shortlisted',
                'Interview',
                'Hired',
                'Rejected',
              ],
            ),
      resumeUrl: (json['resumeUrl'] ?? '').toString(),
      resumeFileName: (json['resumeFileName'] ?? '').toString(),
      resumeOriginalName: (json['resumeOriginalName'] ?? 'resume.pdf').toString(),
      resumeMimeType: (json['resumeMimeType'] ?? 'application/pdf').toString(),
      resumeSize: (json['resumeSize'] as num?)?.toInt() ?? 0,
      coverLetter: (json['coverLetter'] ?? '').toString(),
      status: (json['status'] ?? 'Applied').toString(),
      tags: parsedTags,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      updatedAt: DateTime.tryParse((json['updatedAt'] ?? '').toString()) ??
          DateTime.now(),
      history: parsedHistory,
      notes: parsedNotes,
    );
  }
}
