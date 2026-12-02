import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/application_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/job_provider.dart';
import 'screens/admin_shell.dart';
import 'services/api_service.dart';
import 'theme/app_theme.dart';

void main() {
  final apiService = ApiService();

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiService>.value(value: apiService),
        ChangeNotifierProvider(
          create: (_) => DashboardProvider(apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => ApplicationProvider(apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => JobProvider(apiService),
        ),
      ],
      child: const LoagmaAdminApp(),
    ),
  );
}

class LoagmaAdminApp extends StatelessWidget {
  const LoagmaAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Loagma — Hiring Management',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const AdminShell(),
    );
  }
}
