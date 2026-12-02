import 'package:flutter/foundation.dart';
import '../models/application.dart';
import '../services/api_service.dart';

class ApplicationProvider extends ChangeNotifier {
  final ApiService _api;

  ApplicationProvider(this._api);

  List<Application> _applications = [];
  PaginationMeta _pagination = const PaginationMeta(
    total: 0,
    page: 1,
    limit: 10,
    totalPages: 0,
  );
  Application? _selectedApplication;

  bool _isLoadingList = false;
  bool _isLoadingDetail = false;
  bool _isMutating = false;
  String? _listError;
  String? _detailError;

  // Query state
  String _searchQuery = '';
  String _statusFilter = '';
  String _jobIdFilter = '';
  String _tagFilter = '';
  String _sortOrder = 'desc';
  int _page = 1;
  final int _limit = 10;

  List<Application> get applications => _applications;
  PaginationMeta get pagination => _pagination;
  Application? get selectedApplication => _selectedApplication;
  bool get isLoadingList => _isLoadingList;
  bool get isLoadingDetail => _isLoadingDetail;
  bool get isMutating => _isMutating;
  String? get listError => _listError;
  String? get detailError => _detailError;

  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;
  String get jobIdFilter => _jobIdFilter;
  String get tagFilter => _tagFilter;
  String get sortOrder => _sortOrder;
  int get page => _page;

  List<String> get availableTags {
    final tags = <String>{};
    for (final app in _applications) {
      tags.addAll(app.tags);
    }
    final list = tags.toList()..sort();
    return list;
  }

  Future<void> fetchApplications({int? page}) async {
    if (page != null) {
      _page = page;
    }

    _isLoadingList = true;
    _listError = null;
    notifyListeners();

    try {
      final res = await _api.get(
        '/applications',
        queryParams: {
          'search': _searchQuery,
          'status': _statusFilter,
          'jobId': _jobIdFilter,
          'tag': _tagFilter,
          'sortOrder': _sortOrder,
          'page': _page.toString(),
          'limit': _limit.toString(),
        },
      );

      final rawList = res['data'] as List? ?? const [];
      _applications = rawList
          .whereType<Map<String, dynamic>>()
          .map(Application.fromJson)
          .toList();

      final meta = res['meta'] as Map<String, dynamic>? ?? const {};
      final rawPagination = meta['pagination'] as Map<String, dynamic>?;
      if (rawPagination != null) {
        _pagination = PaginationMeta.fromJson(rawPagination);
      }
      _listError = null;
    } catch (e) {
      _listError = e.toString();
    } finally {
      _isLoadingList = false;
      notifyListeners();
    }
  }

  Future<void> setSearch(String query) async {
    _searchQuery = query.trim();
    await fetchApplications(page: 1);
  }

  Future<void> setStatusFilter(String status) async {
    _statusFilter = status;
    await fetchApplications(page: 1);
  }

  Future<void> setJobFilter(String jobId) async {
    _jobIdFilter = jobId;
    await fetchApplications(page: 1);
  }

  Future<void> setTagFilter(String tag) async {
    _tagFilter = tag;
    await fetchApplications(page: 1);
  }

  Future<void> toggleSortOrder() async {
    _sortOrder = _sortOrder == 'desc' ? 'asc' : 'desc';
    await fetchApplications(page: 1);
  }

  Future<void> clearFilters() async {
    _searchQuery = '';
    _statusFilter = '';
    _jobIdFilter = '';
    _tagFilter = '';
    _sortOrder = 'desc';
    await fetchApplications(page: 1);
  }

  Future<void> fetchApplicationDetail(String id) async {
    _isLoadingDetail = true;
    _detailError = null;
    notifyListeners();

    try {
      final res = await _api.get('/applications/$id');
      final data = res['data'] as Map<String, dynamic>?;
      if (data != null) {
        _selectedApplication = Application.fromJson(data);
      }
      _detailError = null;
    } catch (e) {
      _detailError = e.toString();
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<void> updateApplicationStatus({
    required String applicationId,
    required String status,
    String note = '',
  }) async {
    _isMutating = true;
    notifyListeners();

    try {
      final res = await _api.patch(
        '/applications/$applicationId/status',
        body: {
          'status': status,
          'note': note,
        },
      );

      final data = res['data'] as Map<String, dynamic>?;
      if (data != null) {
        _selectedApplication = Application.fromJson(data);
        _syncListItem(_selectedApplication!);
      }
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<void> addInternalNote({
    required String applicationId,
    required String content,
  }) async {
    _isMutating = true;
    notifyListeners();

    try {
      await _api.post(
        '/applications/$applicationId/notes',
        body: {'content': content},
      );
      await fetchApplicationDetail(applicationId);
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<void> updateTags({
    required String applicationId,
    required List<String> tags,
  }) async {
    _isMutating = true;
    notifyListeners();

    try {
      final res = await _api.patch(
        '/applications/$applicationId/tags',
        body: {'tags': tags},
      );
      final data = res['data'] as Map<String, dynamic>?;
      if (data != null) {
        _selectedApplication = Application.fromJson(data);
        _syncListItem(_selectedApplication!);
      }
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<void> submitApplication({
    required String name,
    required String email,
    required String phone,
    required String jobId,
    required String coverLetter,
    required String tags,
    required Uint8List resumeBytes,
    required String resumeFileName,
  }) async {
    _isMutating = true;
    notifyListeners();

    try {
      await _api.postMultipart(
        '/applications',
        fields: {
          'name': name,
          'email': email,
          'phone': phone,
          'jobId': jobId,
          'coverLetter': coverLetter,
          if (tags.trim().isNotEmpty) 'tags': tags.trim(),
        },
        fileField: 'resume',
        fileBytes: resumeBytes,
        fileName: resumeFileName,
      );
      await fetchApplications(page: 1);
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<void> deleteApplication(String applicationId) async {
    _isMutating = true;
    notifyListeners();

    try {
      await _api.delete('/applications/$applicationId');
      if (_selectedApplication?.id == applicationId) {
        _selectedApplication = null;
      }
      await fetchApplications();
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  void _syncListItem(Application updated) {
    final idx = _applications.indexWhere((a) => a.id == updated.id);
    if (idx != -1) {
      _applications[idx] = updated;
    }
  }

  String getResumePreviewUrl(String applicationId) =>
      _api.resumePreviewUrl(applicationId);

  String getResumeDownloadUrl(String applicationId) =>
      _api.resumeDownloadUrl(applicationId);
}
