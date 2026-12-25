import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spara_mobile/services/api_client.dart';

import 'support/mock_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await setUpTestApi();
  });

  tearDown(tearDownTestApi);

  test(
    'refreshes once for concurrent expired requests and saves the token',
    () async {
      var refreshRequests = 0;
      var retriedRequests = 0;
      ApiClient.instance.setToken('expired-token');
      ApiClient.instance.httpClient = MockClient((request) async {
        if (request.url.path.endsWith('/refresh')) {
          refreshRequests++;
          expect(request.headers['authorization'], 'Bearer expired-token');
          return http.Response(
            jsonEncode({'access_token': 'renewed-token'}),
            200,
            headers: const {'content-type': 'application/json'},
          );
        }

        if (request.url.path.endsWith('/me')) {
          if (request.headers['authorization'] == 'Bearer expired-token') {
            return http.Response(
              jsonEncode({'message': 'Unauthenticated.'}),
              401,
              headers: const {'content-type': 'application/json'},
            );
          }
          retriedRequests++;
          return http.Response(
            jsonEncode({'user': testUserJson}),
            200,
            headers: const {'content-type': 'application/json'},
          );
        }

        return http.Response('', 404);
      });

      await Future.wait([
        ApiClient.instance.get('/me'),
        ApiClient.instance.get('/me'),
      ]);

      expect(refreshRequests, 1);
      expect(retriedRequests, 2);
      expect(ApiClient.instance.token, 'renewed-token');
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString('spara_access_token'), 'renewed-token');
    },
  );
}
