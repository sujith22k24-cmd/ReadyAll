import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:readyall/app.dart';
import 'package:readyall/services/api_client.dart';
import 'package:readyall/services/readyall_api_service.dart';
import 'package:readyall/services/storage_service.dart';
import 'package:readyall/services/token_storage.dart';
import 'package:readyall/state/readyall_controller.dart';

class _EmptyStorage implements StorageService {
  @override
  Future<void> clearState() async {}
  @override
  Future<String?> readRawState() async => null;
  @override
  Future<void> writeRawState(String jsonPayload) async {}
}

class _EmptyTokens implements TokenStorage {
  @override
  Future<void> clearToken() async {}
  @override
  Future<String?> readToken() async => null;
  @override
  Future<void> writeToken(String token) async {}
}

void main() {
  testWidgets('ReadyAllApp renders cleanly', (WidgetTester tester) async {
    final ReadyAllController controller = ReadyAllController(
      storage: _EmptyStorage(),
      tokenStorage: _EmptyTokens(),
      api: ReadyAllApiService(
        client: ApiClient(
          baseUrl: 'http://127.0.0.1:3000',
          httpClient: MockClient((_) async => http.Response('{}', 200)),
        ),
      ),
    );
    await tester.pumpWidget(ReadyAllApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('ReadyAll'), findsWidgets);
  });
}
