class Job {
  final String id;
  final String title;
  final String department;
  final String description;
  final String employmentType;
  final String location;
  final bool isActive;
  final List<String> stages;
  final int applicationCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Job({
    required this.id,
    required this.title,
    required this.department,
    required this.description,
    required this.employmentType,
    required this.location,
    required this.isActive,
    required this.stages,
    this.applicationCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    final rawStages = json['stages'];
    final parsedStages = rawStages is List
        ? rawStages.map((e) => e.toString()).where((s) => s.isNotEmpty).toList()
        : <String>[
            'Applied',
            'Reviewing',
            'Shortlisted',
            'Interview',
            'Hired',
            'Rejected',
          ];

    return Job(
      id: (json['_id'] ?? json['jobId'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled Role').toString(),
      department: (json['department'] ?? 'General').toString(),
      description: (json['description'] ?? '').toString(),
      employmentType: (json['employmentType'] ?? 'Full-time').toString(),
      location: (json['location'] ?? 'Remote').toString(),
      isActive: json['isActive'] == null ? true : json['isActive'] == true,
      stages: parsedStages,
      applicationCount: (json['applicationCount'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }
}
