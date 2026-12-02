import 'package:flutter/foundation.dart';
import '../models/admin_profile.dart';
import '../models/dashboard_stats.dart';
import '../services/api_service.dart';

class DashboardProvider extends ChangeNotifier {
  final ApiService _api;

  DashboardProvider(this._api);

  DashboardStats? _stats;
  AdminProfile? _adminProfile;
  bool _isLoading = false;
  bool _isBackendOnline = false;
  String? _error;

  DashboardStats? get stats => _stats;
  AdminProfile? get adminProfile => _adminProfile;
  bool get isLoading => _isLoading;
  bool get isBackendOnline => _isBackendOnline;
  String? get error => _error;

  Future<void> loadDashboard({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final results = await Future.wait([
        _api.get('/dashboard/stats'),
        _api.get('/admin'),
      ]);

      final statsData = results[0]['data'] as Map<String, dynamic>? ?? {};
      final adminData = results[1]['data'] as Map<String, dynamic>? ?? {};

      _stats = DashboardStats.fromJson(statsData);
      _adminProfile = AdminProfile.fromJson(adminData);
      _isBackendOnline = true;
      _error = null;
    } catch (e) {
      _isBackendOnline = false;
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
