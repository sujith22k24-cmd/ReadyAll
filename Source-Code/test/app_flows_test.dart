import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:readyall/app.dart';
import 'package:readyall/models/emergency_profile.dart';
import 'package:readyall/screens/admin/admin_dashboard_screen.dart';
import 'package:readyall/screens/settings/settings_screen.dart';
import 'package:readyall/screens/sos/sos_screen.dart';
import 'package:readyall/services/api_client.dart';
import 'package:readyall/services/readyall_api_service.dart';
import 'package:readyall/services/storage_service.dart';
import 'package:readyall/services/token_storage.dart';
import 'package:readyall/state/readyall_controller.dart';

class _MemStorage implements StorageService {
  String? raw;

  @override
  Future<String?> readRawState() async => raw;

  @override
  Future<void> writeRawState(String jsonPayload) async => raw = jsonPayload;

  @override
  Future<void> clearState() async => raw = null;
}

class _MemTokenStorage implements TokenStorage {
  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String t) async => token = t;

  @override
  Future<void> clearToken() async => token = null;
}

http.Response _json(Map<String, dynamic> body, [int status = 200]) =>
    http.Response(
      jsonEncode(body),
      status,
      headers: const <String, String>{'content-type': 'application/json'},
    );

ReadyAllController _buildController({
  required String role,
  String? initialToken,
}) {
  final _MemTokenStorage tokens = _MemTokenStorage()..token = initialToken;
  final Map<String, dynamic> userJson = <String, dynamic>{
    'id': 'u1',
    'fullName': role == 'admin' ? 'Admin Tester' : 'Asha Rao',
    'email': role == 'admin' ? 'admin@readyall.test' : 'asha@readyall.test',
    'mobileNumber': '+91 98765 43210',
    'role': role,
    'isActive': true,
    'preferredLanguage': 'English',
  };

  final MockClient mock = MockClient((http.Request req) async {
    final String path = req.url.path;
    if (path == '/api/health') {
      return _json(<String, dynamic>{'success': true, 'database': 'Connected'});
    }
    if (path == '/api/auth/login' || path == '/api/auth/admin/login') {
      return _json(<String, dynamic>{
        'success': true,
        'token': 'fake-jwt-for-widget-test',
        'user': userJson,
      });
    }
    if (path == '/api/auth/me') {
      return _json(<String, dynamic>{'success': true, 'user': userJson});
    }
    if (path == '/api/emergency-card') {
      return _json(<String, dynamic>{
        'success': true,
        'card': <String, dynamic>{
          'profile': <String, dynamic>{
            'fullName': userJson['fullName'],
            'bloodType': 'O+',
            'criticalAlert': 'Uses manual wheelchair',
          },
          'mobility': <String, dynamic>{'mobilityAids': 'Manual wheelchair'},
          'medical': <String, dynamic>{'allergies': 'Penicillin (test)'},
          'communication': <String, dynamic>{'preferredMethods': 'SMS'},
        },
      });
    }
    if (path == '/api/evacuation-plans') {
      return _json(<String, dynamic>{
        'success': true,
        'plans': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'p1',
            'locationType': 'home',
            'locationName': 'Flat 4B',
            'primaryExit': 'North Ramp',
            'assemblyPoint': 'Gate A',
            'steps': <Map<String, dynamic>>[],
            'goBagItems': <Map<String, dynamic>>[],
          },
        ],
      });
    }
    if (path == '/api/contacts') {
      return _json(<String, dynamic>{
        'success': true,
        'contacts': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'c1',
            'name': 'Ravi Kumar',
            'role': 'neighbour',
            'phone': '+91 90000 11111',
            'shareMobility': true,
            'shareMedical': false,
            'shareCommunication': true,
            'shareEvacuation': true,
          },
        ],
      });
    }
    if (path == '/api/contacts/shares/history') {
      return _json(<String, dynamic>{'success': true, 'shares': <dynamic>[]});
    }
    if (path == '/api/sos' && req.method == 'GET') {
      return _json(<String, dynamic>{'success': true, 'requests': <dynamic>[]});
    }
    if (path == '/api/sos' && req.method == 'POST') {
      return _json(<String, dynamic>{
        'success': true,
        'sos': <String, dynamic>{
          'id': 's1',
          'description': 'Need transfer help',
          'status': 'pending',
        },
      }, 201);
    }
    if (path == '/api/admin/dashboard') {
      return _json(<String, dynamic>{
        'success': true,
        'stats': <String, dynamic>{
          'totalUsers': 3,
          'activeUsers': 3,
          'adminCount': 1,
          'pendingSos': 1,
          'activeShares': 0,
        },
      });
    }
    if (path == '/api/admin/users') {
      return _json(<String, dynamic>{'success': true, 'users': <dynamic>[userJson]});
    }
    if (path == '/api/admin/sos') {
      return _json(<String, dynamic>{'success': true, 'requests': <dynamic>[]});
    }
    if (path == '/api/admin/audit-logs') {
      return _json(<String, dynamic>{
        'success': true,
        'logs': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'l1',
            'eventType': 'login_succeeded',
            'actorId': 'u1',
            'succeeded': true,
            'note': 'Admin login succeeded.',
          },
        ],
      });
    }
    return _json(<String, dynamic>{'success': false, 'message': 'Not mocked'}, 404);
  });

  return ReadyAllController(
    storage: _MemStorage(),
    tokenStorage: tokens,
    api: ReadyAllApiService(
      client: ApiClient(baseUrl: 'http://127.0.0.1:3000', httpClient: mock),
    ),
  );
}

void main() {
  testWidgets('Unauthenticated user sees AuthScreen on default startup',
      (WidgetTester tester) async {
    final ReadyAllController controller =
        _buildController(role: 'user', initialToken: null);
    await tester.pumpWidget(ReadyAllApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('ReadyAll'), findsOneWidget);
    expect(find.text('Sign In'), findsWidgets);
    expect(find.text('Register'), findsOneWidget);
    expect(controller.isDevBypassActive, isFalse);

    // Empty login submit shows validation messages
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pump();
    expect(find.text('Email address is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('Optional dev login bypass opens Home Dashboard directly and keeps admin blocked',
      (WidgetTester tester) async {
    final ReadyAllController controller =
        _buildController(role: 'user', initialToken: null);
    await tester.pumpWidget(
      ReadyAllApp(controller: controller, skipLoginOverride: true),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Friend'), findsOneWidget);
    expect(find.text('Emergency Readiness'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(controller.isAuthenticated, isFalse);
    expect(controller.isDevBypassActive, isTrue);

    // All tabs are reachable without logging in
    await tester.tap(find.text('Info Card'));
    await tester.pumpAndSettle();
    expect(find.text('Emergency Info Card'), findsOneWidget);

    await tester.tap(find.text('Evac Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Evacuation Plans'), findsOneWidget);

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(find.text('Contacts & Share'), findsOneWidget);

    // Local Emergency Card editing works without logging in
    final bool saved = await controller.saveEmergencyCard(
      profile: const EmergencyProfile(fullName: 'Dev Preview User'),
    );
    expect(saved, isTrue);
    expect(controller.state.profile.fullName, 'Dev Preview User');

    // Settings hides Change Password and Log out in dev bypass mode
    await tester.pumpWidget(
      MaterialApp(home: SettingsScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Development Preview Mode'), findsOneWidget);
    expect(find.text('Change Password'), findsNothing);
    expect(find.text('Log out'), findsNothing);

    // Admin dashboard remains strictly blocked without real admin auth
    await tester.pumpWidget(
      MaterialApp(home: AdminDashboardScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Access denied. Administrator role is required.'),
      findsOneWidget,
    );
  });

  testWidgets('Authenticated user navigates across all 4 tabs and opens SOS',
      (WidgetTester tester) async {
    final ReadyAllController controller =
        _buildController(role: 'user', initialToken: 'jwt-valid');
    await tester.pumpWidget(ReadyAllApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Asha Rao'), findsOneWidget);
    expect(find.text('Emergency Readiness'), findsOneWidget);

    // Navigate to Info Card
    await tester.tap(find.text('Info Card'));
    await tester.pumpAndSettle();
    expect(find.text('Emergency Info Card'), findsOneWidget);
    expect(find.text('Open High-Contrast Responder Card'), findsOneWidget);

    // Open High-Contrast Responder Card
    await tester.tap(find.text('Open High-Contrast Responder Card'));
    await tester.pumpAndSettle();
    expect(find.text('Responder Card'), findsOneWidget);
    expect(find.text('ALERT: Uses manual wheelchair'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Navigate to Evac Plan
    await tester.tap(find.text('Evac Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Flat 4B'), findsOneWidget);
    expect(find.text('Primary Exit: North Ramp'), findsOneWidget);

    // Navigate to Contacts & Share
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('Preview & Share'), findsOneWidget);

    // Open SOS screen -> submit disabled until consent checked
    await tester.pumpWidget(
      MaterialApp(home: SosScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
    final FilledButton btnBefore =
        tester.widget<FilledButton>(find.byType(FilledButton));
    expect(btnBefore.onPressed, isNull);
  });

  testWidgets('Standard user is blocked from AdminDashboardScreen',
      (WidgetTester tester) async {
    final ReadyAllController controller =
        _buildController(role: 'user', initialToken: 'jwt-user');
    await controller.initialize();
    await tester.pumpWidget(
      MaterialApp(home: AdminDashboardScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Access denied. Administrator role is required.'),
      findsOneWidget,
    );
  });

  testWidgets('Admin user sees dashboard stats, users, and audit logs',
      (WidgetTester tester) async {
    final ReadyAllController controller =
        _buildController(role: 'admin', initialToken: 'jwt-admin');
    await tester.pumpWidget(ReadyAllApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Admin Dashboard'), findsOneWidget);
    expect(find.text('Users: 3'), findsOneWidget);
    expect(find.text('Admin Tester'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('login_succeeded'), findsOneWidget);
  });
}
