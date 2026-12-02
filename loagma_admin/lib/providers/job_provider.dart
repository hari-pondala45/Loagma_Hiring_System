import 'package:flutter/foundation.dart';
import '../models/job.dart';
import '../services/api_service.dart';

class JobProvider extends ChangeNotifier {
  final ApiService _api;

  JobProvider(this._api);

  List<Job> _jobs = [];
  bool _isLoading = false;
  bool _isMutating = false;
  String? _error;

  List<Job> get jobs => _jobs;
  List<Job> get activeJobs => _jobs.where((j) => j.isActive).toList();
  bool get isLoading => _isLoading;
  bool get isMutating => _isMutating;
  String? get error => _error;

  List<String> get allUniqueStages {
    final seen = <String>{};
    final result = <String>[];
    for (final job in _jobs) {
      for (final stage in job.stages) {
        if (seen.add(stage)) {
          result.add(stage);
        }
      }
    }
    if (result.isEmpty) {
      return const [
        'Applied',
        'Reviewing',
        'Shortlisted',
        'Interview',
        'Hired',
        'Rejected',
      ];
    }
    return result;
  }

  Future<void> fetchJobs({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final res = await _api.get('/jobs');
      final rawList = res['data'] as List? ?? const [];
      _jobs = rawList
          .whereType<Map<String, dynamic>>()
          .map(Job.fromJson)
          .toList();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createJob({
    required String title,
    required String department,
    required String description,
    required String employmentType,
    required String location,
    required bool isActive,
    required List<String> stages,
  }) async {
    _isMutating = true;
    notifyListeners();

    try {
      await _api.post(
        '/jobs',
        body: {
          'title': title,
          'department': department,
          'description': description,
          'employmentType': employmentType,
          'location': location,
          'isActive': isActive,
          'stages': stages,
        },
      );
      await fetchJobs(silent: true);
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<void> updateJob({
    required String id,
    required String title,
    required String department,
    required String description,
    required String employmentType,
    required String location,
    required bool isActive,
    required List<String> stages,
  }) async {
    _isMutating = true;
    notifyListeners();

    try {
      await _api.put(
        '/jobs/$id',
        body: {
          'title': title,
          'department': department,
          'description': description,
          'employmentType': employmentType,
          'location': location,
          'isActive': isActive,
          'stages': stages,
        },
      );
      await fetchJobs(silent: true);
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<void> toggleJobActive(Job job) async {
    await updateJob(
      id: job.id,
      title: job.title,
      department: job.department,
      description: job.description,
      employmentType: job.employmentType,
      location: job.location,
      isActive: !job.isActive,
      stages: job.stages,
    );
  }

  Future<void> deleteJob(String id) async {
    _isMutating = true;
    notifyListeners();

    try {
      await _api.delete('/jobs/$id');
      await fetchJobs(silent: true);
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }
}
