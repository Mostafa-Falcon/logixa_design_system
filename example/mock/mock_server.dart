// Standalone mock API server for local development.
//
// Run it from the package root with:
//
//     dart run example/mock/mock_server.dart
//
// It serves deterministic sample data for the ERP dashboards and the
// enterprise table so front-end work never waits for a real backend.
// Only `dart:io` is used: no external packages, so it also runs offline.
//
// Endpoints (all JSON, CORS enabled, `X-Mock-Latency` optional):
//   GET  /health                      -> liveness probe
//   GET  /api/dashboard/kpis          -> KPI tiles for the dashboard
//   GET  /api/dashboard/revenue       -> monthly revenue series
//   GET  /api/dashboard/activity      -> recent activity feed entries
//   GET  /api/customers               -> paginated, searchable customer rows
//   GET  /api/customers/:id           -> single customer
//   POST /api/auth/login              -> { email, password } -> token or 401
//   GET  /api/seed                    -> resets the in-memory dataset
//
// Query parameters on /api/customers:
//   page (1-based), pageSize, q (search on name/email/city), status.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// One row in the mock customer table.
class MockCustomer {
  MockCustomer({
    required this.id,
    required this.name,
    required this.email,
    required this.city,
    required this.status,
    required this.revenue,
  });

  final String id;
  final String name;
  final String email;
  final String city;
  final String status;
  final double revenue;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'email': email,
    'city': city,
    'status': status,
    'revenue': revenue,
  };
}

/// Mutable in-memory dataset served by the mock server.
class MockData {
  /// Wraps [customers] as the in-memory dataset.
  ///
  /// The constructor takes a friendly public parameter name (`customers`)
  /// instead of exposing the private backing field directly.
  // ignore: prefer_initializing_formals
  MockData({required List<MockCustomer> customers}) : _customers = customers;

  /// Default sample rows covering the two statuses used by the example app.
  factory MockData.seed() => MockData(
    customers: <MockCustomer>[
      MockCustomer(
        id: 'C-1001',
        name: 'شركة النور للتوزيع',
        email: 'sales@alnoor.example',
        city: 'القاهرة',
        status: 'active',
        revenue: 48200,
      ),
      MockCustomer(
        id: 'C-1002',
        name: 'مؤسسة الفجر التجارية',
        email: 'ops@alfajr.example',
        city: 'الإسكندرية',
        status: 'active',
        revenue: 31800,
      ),
      MockCustomer(
        id: 'C-1003',
        name: 'مطاعم البحر الأحمر',
        email: 'hello@redsea.example',
        city: 'الغردقة',
        status: 'trial',
        revenue: 12950,
      ),
      MockCustomer(
        id: 'C-1004',
        name: 'مخازن الدلتا',
        email: 'info@delta.example',
        city: 'المنصورة',
        status: 'active',
        revenue: 27640,
      ),
      MockCustomer(
        id: 'C-1005',
        name: 'شركة الأمل للشحن',
        email: 'ship@amal.example',
        city: 'أسيوط',
        status: 'paused',
        revenue: 8900,
      ),
      MockCustomer(
        id: 'C-1006',
        name: 'متاجر الصعيد',
        email: 'store@sa3eed.example',
        city: 'سوهاج',
        status: 'trial',
        revenue: 6120,
      ),
    ],
  );

  final List<MockCustomer> _customers;

  List<MockCustomer> get customers =>
      List<MockCustomer>.unmodifiable(_customers);

  /// Returns a database-readable snapshot for a status filter.
  List<MockCustomer> filtered({required String query, required String status}) {
    final normalized = query.trim().toLowerCase();
    return _customers.where((MockCustomer c) {
      final matchesQuery =
          normalized.isEmpty ||
          c.name.toLowerCase().contains(normalized) ||
          c.email.toLowerCase().contains(normalized) ||
          c.city.toLowerCase().contains(normalized) ||
          c.id.toLowerCase().contains(normalized);
      final matchesStatus = status.isEmpty || c.status == status;
      return matchesQuery && matchesStatus;
    }).toList();
  }
}

/// Fixed response used by POST /api/auth/login.
class MockAuth {
  const MockAuth({required this.email, required this.password});

  final String email;
  final String password;

  /// Demo account accepted by the mock server.
  static const MockAuth demo = MockAuth(
    email: 'demo@logixa.example',
    password: 'demo1234',
  );
}

/// HTTP server exposing the mock dataset over `dart:io`.
class MockServer {
  MockServer({MockData? data, this.host = '127.0.0.1', this.port = 8080})
    : data = data ?? MockData.seed();

  final MockData data;
  final String host;
  final int port;
  HttpServer? _server;

  /// The port the server bound to, available after [start].
  int get boundPort => _server?.port ?? port;

  /// Starts listening. Returns once the socket is bound.
  Future<void> start() async {
    _server = await HttpServer.bind(host, port);
    _server!.listen(_handle);
  }

  /// Stops the server and releases the socket.
  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
  }

  Future<void> _handle(HttpRequest request) async {
    final latency = int.tryParse(request.headers.value('x-mock-latency') ?? '');
    if (latency != null && latency > 0) {
      // Simulates a slow backend; tests use it to exercise loading states.
      await Future<void>.delayed(Duration(milliseconds: latency));
    }

    _cors(request);
    final path = request.uri.path;
    final method = request.method;
    try {
      // Auth login is the only async route because it reads the request body.
      if (method == 'POST' && path == '/api/auth/login') {
        await _handleLogin(request);
        return;
      }
      switch ((method, path)) {
        case ('OPTIONS', _):
          _empty(request, HttpStatus.noContent);
        case ('GET', '/health'):
          _json(request, <String, Object?>{'status': 'ok'});
        case ('GET', '/api/dashboard/kpis'):
          _json(request, _kpis());
        case ('GET', '/api/dashboard/revenue'):
          _json(request, _revenue());
        case ('GET', '/api/dashboard/activity'):
          _json(request, _activity());
        case ('GET', '/api/customers'):
          _json(request, _customersPage(request));
        case ('GET', '/api/seed'):
          _json(request, <String, Object?>{'seeded': data.customers.length});
        default:
          if (path.startsWith('/api/customers/') && method == 'GET') {
            _handleCustomer(request, path);
          } else {
            _json(request, <String, Object?>{
              'error': 'not_found',
            }, status: HttpStatus.notFound);
          }
      }
    } on Object catch (error) {
      _json(request, <String, Object?>{
        'error': 'internal_error',
        'detail': '$error',
      }, status: HttpStatus.internalServerError);
    }
  }

  void _cors(HttpRequest request) {
    // Allow the Flutter Web example app (served from another port) to call
    // the mock server during local development.
    request.response.headers
      ..set('Access-Control-Allow-Origin', '*')
      ..set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
      ..set('Access-Control-Allow-Headers', 'Content-Type, X-Mock-Latency');
  }

  Map<String, Object?> _kpis() => <String, Object?>{
    'items': <Map<String, Object?>>[
      <String, Object?>{
        'title': 'إجمالي المبيعات',
        'value': '21,581.00 ج.م',
        'trend': '+14%',
        'positive': true,
      },
      <String, Object?>{
        'title': 'الطلبات',
        'value': '1,284',
        'trend': '+9%',
        'positive': true,
      },
      <String, Object?>{
        'title': 'العملاء',
        'value': '842',
        'trend': '+6%',
        'positive': true,
      },
      <String, Object?>{
        'title': 'المخزون المنخفض',
        'value': '12',
        'trend': '-3%',
        'positive': false,
      },
    ],
  };

  Map<String, Object?> _revenue() => <String, Object?>{
    'labels': <String>['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو'],
    'values': <double>[18200, 21400, 19950, 26100, 24800, 31200],
  };

  Map<String, Object?> _activity() => <String, Object?>{
    'items': <Map<String, Object?>>[
      <String, Object?>{'title': 'تم تأكيد طلب #4821', 'time': 'منذ 2 دقيقة'},
      <String, Object?>{
        'title': 'تم تحديث مخزون SKU-003021',
        'time': 'منذ 18 دقيقة',
      },
      <String, Object?>{
        'title': 'عميل جديد: شركة الأمل للشحن',
        'time': 'منذ ساعة',
      },
    ],
  };

  Map<String, Object?> _customersPage(HttpRequest request) {
    final params = request.uri.queryParameters;
    final page = int.tryParse(params['page'] ?? '') ?? 1;
    final pageSize = int.tryParse(params['pageSize'] ?? '') ?? 25;
    final query = params['q'] ?? '';
    final status = params['status'] ?? '';

    final rows = data.filtered(query: query, status: status);
    final start = ((page - 1) * pageSize).clamp(0, rows.length);
    final end = (start + pageSize).clamp(0, rows.length);

    return <String, Object?>{
      'items': rows
          .skip(start)
          .take(end - start)
          .map((MockCustomer c) => c.toJson())
          .toList(),
      'page': page,
      'pageSize': pageSize,
      'total': rows.length,
    };
  }

  void _handleCustomer(HttpRequest request, String path) {
    final id = path.split('/').last;
    final match = data.customers.where((MockCustomer c) => c.id == id);
    if (match.isEmpty) {
      return _json(request, <String, Object?>{
        'error': 'not_found',
      }, status: HttpStatus.notFound);
    }
    return _json(request, match.first.toJson());
  }

  Future<void> _handleLogin(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    Map<String, Object?> credentials;
    try {
      credentials = jsonDecode(body) as Map<String, Object?>;
    } on Object {
      credentials = const <String, Object?>{};
    }
    final email = credentials['email'];
    final password = credentials['password'];
    if (email == MockAuth.demo.email && password == MockAuth.demo.password) {
      return _json(request, <String, Object?>{
        'token': 'mock-token',
        'user': <String, Object?>{'email': email, 'name': 'Demo User'},
      });
    }
    return _json(request, <String, Object?>{
      'error': 'invalid_credentials',
    }, status: HttpStatus.unauthorized);
  }

  void _json(
    HttpRequest request,
    Object? payload, {
    int status = HttpStatus.ok,
  }) {
    request.response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(payload))
      ..close();
  }

  void _empty(HttpRequest request, int status) {
    request.response
      ..statusCode = status
      ..close();
  }
}

/// Entrypoint: `dart run example/mock/mock_server.dart [port]`.
Future<void> main(List<String> args) async {
  final port = args.isEmpty ? 8080 : int.parse(args.first);
  final server = MockServer(port: port);
  await server.start();
  stdout
    ..writeln('Mock API listening on http://${server.host}:${server.boundPort}')
    ..writeln('  GET  /health')
    ..writeln('  GET  /api/dashboard/kpis')
    ..writeln('  GET  /api/dashboard/revenue')
    ..writeln('  GET  /api/dashboard/activity')
    ..writeln('  GET  /api/customers?page=1&pageSize=25&q=&status=')
    ..writeln('  GET  /api/customers/:id')
    ..writeln('  POST /api/auth/login');
}
