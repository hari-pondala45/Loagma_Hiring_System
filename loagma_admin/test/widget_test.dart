import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:loagma_admin/providers/application_provider.dart';
import 'package:loagma_admin/providers/dashboard_provider.dart';
import 'package:loagma_admin/providers/job_provider.dart';
import 'package:loagma_admin/screens/admin_shell.dart';
import 'package:loagma_admin/services/api_service.dart';
import 'package:loagma_admin/theme/app_theme.dart';
import 'package:loagma_admin/widgets/status_badge.dart';

class FakeApiService extends ApiService {
  FakeApiService() : super(baseUrl: 'http://localhost:5000/api');

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    if (path == '/dashboard/stats') {
      return {
        'success': true,
        'data': {
          'totalApplications': 14,
          'newApplications': 3,
          'reviewingApplications': 2,
          'shortlistedApplications': 3,
          'interviewApplications': 2,
          'hiredApplications': 1,
          'rejectedApplications': 1,
          'totalJobs': 3,
          'activeJobs': 3,
          'statusBreakdown': [
            {'status': 'Applied', 'count': 3},
            {'status': 'Shortlisted', 'count': 3},
          ],
          'applicationsByJob': [
            {'jobId': 'j1', 'title': 'Founding Engineer', 'count': 5},
            {'jobId': 'j2', 'title': 'Flutter Developer', 'count': 6},
          ],
          'recentApplications': [],
        },
      };
    }

    if (path == '/admin') {
      return {
        'success': true,
        'data': {
          '_id': 'a1',
          'name': 'Arnav Mehta',
          'email': 'arnav.hiring@loagma.demo',
          'role': 'Hiring Lead',
          'isActive': true,
        },
      };
    }

    if (path == '/jobs') {
      return {
        'success': true,
        'data': [
          {
            '_id': 'j1',
            'title': 'Founding Engineer',
            'department': 'Engineering',
            'employmentType': 'Full-time',
            'location': 'Bengaluru',
            'isActive': true,
            'applicationCount': 5,
            'stages': ['Applied', 'Reviewing', 'Shortlisted', 'Interview', 'Hired', 'Rejected'],
          },
        ],
      };
    }

    if (path == '/applications') {
      return {
        'success': true,
        'data': [
          {
            '_id': 'app1',
            'applicant': {
              '_id': 'u1',
              'name': 'Aarav Sharma',
              'email': 'aarav.sharma@example.com',
              'phone': '+91 9810011001',
            },
            'job': {
              '_id': 'j1',
              'title': 'Founding Engineer',
              'department': 'Engineering',
              'stages': ['Applied', 'Reviewing', 'Shortlisted', 'Interview', 'Hired', 'Rejected'],
            },
            'resumeUrl': '/api/applications/app1/resume',
            'resumeFileName': 'seed-aarav.pdf',
            'resumeOriginalName': 'Aarav_Sharma_Resume.pdf',
            'resumeMimeType': 'application/pdf',
            'resumeSize': 1024,
            'coverLetter': 'Excited to join Loagma.',
            'status': 'Interview',
            'tags': ['Backend', 'Node.js'],
            'createdAt': '2026-12-01T10:00:00.000Z',
            'updatedAt': '2026-12-01T10:00:00.000Z',
          },
        ],
        'meta': {
          'pagination': {'total': 1, 'page': 1, 'limit': 10, 'totalPages': 1},
        },
      };
    }

    if (path == '/applications/app1') {
      return {
        'success': true,
        'data': {
          '_id': 'app1',
          'applicant': {
            '_id': 'u1',
            'name': 'Aarav Sharma',
            'email': 'aarav.sharma@example.com',
            'phone': '+91 9810011001',
          },
          'job': {
            '_id': 'j1',
            'title': 'Founding Engineer',
            'department': 'Engineering',
            'location': 'Bengaluru',
            'stages': ['Applied', 'Reviewing', 'Shortlisted', 'Interview', 'Hired', 'Rejected'],
          },
          'resumeUrl': '/api/applications/app1/resume',
          'resumeFileName': 'seed-aarav.pdf',
          'resumeOriginalName': 'Aarav_Sharma_Resume.pdf',
          'resumeMimeType': 'application/pdf',
          'resumeSize': 1024,
          'coverLetter': 'Excited to join Loagma.',
          'status': 'Interview',
          'tags': ['Backend', 'Node.js'],
          'createdAt': '2026-12-01T10:00:00.000Z',
          'updatedAt': '2026-12-01T10:00:00.000Z',
          'history': [],
          'notes': [],
        },
      };
    }

    return {'success': true, 'data': {}};
  }
}

Widget _buildTestApp(FakeApiService api) {
  return MultiProvider(
    providers: [
      Provider<ApiService>.value(value: api),
      ChangeNotifierProvider(create: (_) => DashboardProvider(api)),
      ChangeNotifierProvider(create: (_) => ApplicationProvider(api)),
      ChangeNotifierProvider(create: (_) => JobProvider(api)),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      home: const AdminShell(),
    ),
  );
}

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('StatusBadge renders stage label', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: StatusBadge(status: 'Shortlisted')),
      ),
    );
    expect(find.text('Shortlisted'), findsOneWidget);
  });

  testWidgets('AdminShell desktop flow renders Dashboard, Applications, Candidate Details, and Jobs without overflow', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final api = FakeApiService();
    await tester.pumpWidget(_buildTestApp(api));
    await tester.pumpAndSettle();

    expect(find.text('LOAGMA'), findsOneWidget);
    expect(find.text('Hiring Overview'), findsOneWidget);
    expect(find.text('Total Applications'), findsOneWidget);

    // Navigate to Applications
    await tester.tap(find.text('Applications'));
    await tester.pumpAndSettle();
    expect(find.text('Aarav Sharma'), findsOneWidget);

    // Open Candidate Details
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    expect(find.text('Hiring Pipeline'), findsOneWidget);
    expect(find.text('Internal Team Notes'), findsOneWidget);
    expect(find.text('Stage History Timeline'), findsOneWidget);

    // Navigate to Jobs
    await tester.tap(find.text('Jobs'));
    await tester.pumpAndSettle();
    expect(find.text('Founding Engineer'), findsOneWidget);
  });

  testWidgets('AdminShell mobile viewport renders without layout overflow', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final api = FakeApiService();
    await tester.pumpWidget(_buildTestApp(api));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
  });
}
