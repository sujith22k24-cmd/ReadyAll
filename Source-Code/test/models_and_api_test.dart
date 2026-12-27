import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:readyall/core/config/api_config.dart';
import 'package:readyall/core/utils/readiness_calculator.dart';
import 'package:readyall/core/utils/share_formatter.dart';
import 'package:readyall/core/utils/validators.dart';
import 'package:readyall/models/emergency_profile.dart';
import 'package:readyall/models/evacuation_plan.dart';
import 'package:readyall/models/readyall_state.dart';
import 'package:readyall/models/trusted_contact.dart';
import 'package:readyall/services/api_client.dart';

void main() {
  group('ApiConfig', () {
    test('normalizes trailing slashes and validates URLs', () {
      expect(ApiConfig.normalize('http://192.168.1.5:3000///'),
          'http://192.168.1.5:3000');
      expect(ApiConfig.isValidBaseUrl('http://192.168.1.5:3000'), isTrue);
      expect(ApiConfig.isValidBaseUrl('https://api.readyall.app'), isTrue);
      expect(ApiConfig.isValidBaseUrl('not-a-url'), isFalse);
      expect(ApiConfig.isPublicHttpsUrl('https://readyall-backend.onrender.com'), isTrue);
      expect(ApiConfig.isPublicHttpsUrl('http://readyall-backend.onrender.com'), isFalse);
      expect(ApiConfig.isPublicHttpsUrl('https://192.168.1.10:3000'), isFalse);
      expect(ApiConfig.isPublicHttpsUrl('https://10.0.2.2:3000'), isFalse);
      expect(ApiConfig.isPublicHttpsUrl('https://localhost:3000'), isFalse);
      expect(ApiConfig.isPublicHttpsUrl('https://127.0.0.1:3000'), isFalse);
    });
  });

  group('Validators', () {
    test('validates email, phone, and strong passwords', () {
      expect(Validators.email('asha@example.com'), isNull);
      expect(Validators.email('invalid'), isNotNull);
      expect(Validators.phone('+91 98765 43210'), isNull);
      expect(Validators.phone('12'), isNotNull);
      expect(Validators.password('StrongPass1'), isNull);
      expect(Validators.password('weak'), isNotNull);
      expect(Validators.confirmPassword('Nope1234', 'StrongPass1'), isNotNull);
    });
  });

  group('Models JSON round-trip & readiness', () {
    test('ReadyAllState serializes and restores cleanly', () {
      const ReadyAllState state = ReadyAllState(
        profile: EmergencyProfile(
          fullName: 'Asha Rao',
          bloodType: 'O+',
          criticalAlert: 'Uses manual wheelchair',
        ),
        mobilityNeeds: MobilityNeeds(mobilityAids: 'Wheelchair'),
        medicalNeeds: MedicalNeeds(allergies: 'Penicillin'),
        communicationNeeds: CommunicationNeeds(preferredMethods: 'Text'),
        evacuationPlans: <EvacuationPlan>[
          EvacuationPlan(
            id: 'p1',
            locationType: EvacuationLocationType.home,
            locationName: 'Apartment 4B',
            primaryExit: 'North ramp',
          ),
        ],
        contacts: <TrustedContact>[
          TrustedContact(
            id: 'c1',
            name: 'Ravi',
            role: ContactRole.neighbour,
            phone: '+91 90000 00000',
          ),
        ],
      );

      final ReadyAllState restored =
          ReadyAllState.fromJson(jsonDecode(jsonEncode(state.toJson())) as Map<String, dynamic>);

      expect(restored.profile.fullName, 'Asha Rao');
      expect(restored.medicalNeeds.allergies, 'Penicillin');
      expect(restored.evacuationPlans.single.primaryExit, 'North ramp');
      expect(restored.contacts.single.shareMedical, isFalse);

      final ReadinessSummary summary = ReadinessCalculator.calculate(restored);
      expect(summary.completedSections, 6);
      expect(summary.totalSections, 7);
      expect(summary.percentage, 86);
    });
  });

  group('ShareFormatter privacy filtering', () {
    test('omits medical and mobility fields when toggled off', () {
      const ReadyAllState state = ReadyAllState(
        profile: EmergencyProfile(fullName: 'Asha', bloodType: 'A+'),
        mobilityNeeds: MobilityNeeds(mobilityAids: 'Walker'),
        medicalNeeds: MedicalNeeds(allergies: 'Peanuts'),
        communicationNeeds: CommunicationNeeds(preferredMethods: 'Large print'),
      );
      const TrustedContact contact = TrustedContact(
        id: '1',
        name: 'Neighbour',
        role: ContactRole.neighbour,
        phone: '9999999999',
        shareMobility: false,
        shareMedical: false,
        shareCommunication: true,
        shareEvacuation: false,
      );

      final String text = ShareFormatter.buildForContact(
        state: state,
        contact: contact,
      );
      expect(text.contains('Large print'), isTrue);
      expect(text.contains('Peanuts'), isFalse);
      expect(text.contains('A+'), isFalse);
      expect(text.contains('Walker'), isFalse);
    });
  });

  group('ApiClient', () {
    test('attaches Bearer token and parses API errors', () async {
      String? capturedAuth;
      final MockClient mock = MockClient((http.Request req) async {
        capturedAuth = req.headers['Authorization'];
        if (req.url.path == '/api/health') {
          return http.Response('{"success":true,"database":"Connected"}', 200);
        }
        return http.Response('{"success":false,"message":"Unauthorized"}', 401);
      });

      final ApiClient client = ApiClient(
        baseUrl: 'http://127.0.0.1:3000',
        httpClient: mock,
      );
      client.setAuthToken('jwt-token-123');

      final Map<String, dynamic> ok = await client.get('/api/health');
      expect(ok['database'], 'Connected');
      expect(capturedAuth, 'Bearer jwt-token-123');

      expect(
        () => client.get('/api/emergency-card'),
        throwsA(isA<ApiException>().having((ApiException e) => e.isUnauthorized, '401', isTrue)),
      );
    });

    test('retries transient GET failures once and never auto-retries POST', () async {
      int getCalls = 0;
      int postCalls = 0;
      final MockClient mock = MockClient((http.Request req) async {
        if (req.method == 'GET') {
          getCalls++;
          if (getCalls == 1) {
            throw Exception('Temporary network drop');
          }
          return http.Response('{"success":true,"database":"Connected"}', 200);
        }
        postCalls++;
        throw Exception('Temporary network drop');
      });

      final ApiClient client = ApiClient(
        baseUrl: 'https://readyall-backend.onrender.com',
        httpClient: mock,
        maxGetRetries: 1,
      );

      final Map<String, dynamic> res = await client.get('/api/health');
      expect(res['database'], 'Connected');
      expect(getCalls, 2);

      await expectLater(
        () => client.post('/api/sos', body: <String, dynamic>{'x': 1}),
        throwsA(isA<ApiException>()),
      );
      expect(postCalls, 1);
    });
  });
}
