import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../mock/mock_server.dart';

/// Boots a [MockServer] on an ephemeral loopback port for one test.
Future<MockServer> _startServer() async {
  final server = MockServer(port: 0);
  await server.start();
  addTearDown(server.stop);
  return server;
}

/// Issues a GET and returns the decoded JSON body plus the status code.
Future<({int status, Map<String, Object?> body})> _get(
  MockServer server,
  String path, {
  Map<String, String>? headers,
}) async {
  final client = HttpClient();
  addTearDown(client.close);
  final request = await client.getUrl(
    Uri.parse('http://${server.host}:${server.boundPort}$path'),
  );
  headers?.forEach(request.headers.set);
  final response = await request.close();
  final body = await utf8.decoder.bind(response).join();
  return (
    status: response.statusCode,
    body: body.isEmpty
        ? <String, Object?>{}
        : jsonDecode(body) as Map<String, Object?>,
  );
}

/// Issues a POST with a JSON body and returns the status code.
Future<int> _post(
  MockServer server,
  String path, {
  required Map<String, Object?> body,
}) async {
  final client = HttpClient();
  addTearDown(client.close);
  final request = await client.postUrl(
    Uri.parse('http://${server.host}:${server.boundPort}$path'),
  );
  request.headers.contentType = ContentType.json;
  request.write(jsonEncode(body));
  final response = await request.close();
  await response.drain<void>();
  return response.statusCode;
}

void main() {
  group('MockServer', () {
    test('serves health and dashboard endpoints', () async {
      final server = await _startServer();

      final health = await _get(server, '/health');
      expect(health.status, HttpStatus.ok);
      expect(health.body['status'], 'ok');

      final kpis = await _get(server, '/api/dashboard/kpis');
      expect(kpis.status, HttpStatus.ok);
      expect(kpis.body['items'], isA<List<Object?>>());
      expect((kpis.body['items']! as List<Object?>).length, 4);

      final revenue = await _get(server, '/api/dashboard/revenue');
      expect(revenue.body['values'], hasLength(6));
    });

    test('filters customers by query and status with pagination', () async {
      final server = await _startServer();

      final all = await _get(server, '/api/customers?pageSize=2');
      expect(all.body['total'], 6);
      expect(all.body['items'], hasLength(2));

      // Arabic query for "Cairo" narrows to the one Cairo row.
      final cairo = await _get(
        server,
        '/api/customers?q=${Uri.encodeQueryComponent('القاهرة')}',
      );
      expect(cairo.body['total'], 1);

      final active = await _get(server, '/api/customers?status=active');
      expect(active.body['total'], 3);
    });

    test('serves single customers and 404s unknown ids', () async {
      final server = await _startServer();

      final found = await _get(server, '/api/customers/C-1001');
      expect(found.status, HttpStatus.ok);
      expect(found.body['id'], 'C-1001');

      final missing = await _get(server, '/api/customers/C-9999');
      expect(missing.status, HttpStatus.notFound);
    });

    test('accepts the demo login and rejects bad credentials', () async {
      final server = await _startServer();

      final ok = await _post(
        server,
        '/api/auth/login',
        body: <String, Object?>{
          'email': MockAuth.demo.email,
          'password': MockAuth.demo.password,
        },
      );
      expect(ok, HttpStatus.ok);

      final rejected = await _post(
        server,
        '/api/auth/login',
        body: const <String, Object?>{'email': 'x', 'password': 'y'},
      );
      expect(rejected, HttpStatus.unauthorized);
    });

    test('honours the X-Mock-Latency header', () async {
      final server = await _startServer();
      final watch = Stopwatch()..start();
      await _get(
        server,
        '/health',
        headers: <String, String>{'x-mock-latency': '120'},
      );
      watch.stop();
      expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(100));
    });

    test('answers OPTIONS with CORS headers', () async {
      final server = await _startServer();
      final client = HttpClient();
      addTearDown(client.close);
      final request = await client.openUrl(
        'OPTIONS',
        Uri.parse('http://${server.host}:${server.boundPort}/api/customers'),
      );
      final response = await request.close();
      await response.drain<void>();
      expect(response.statusCode, HttpStatus.noContent);
      expect(response.headers.value('access-control-allow-origin'), '*');
    });
  });
}
