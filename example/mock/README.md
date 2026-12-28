# Mock API Server

A zero-dependency, `dart:io`-only mock backend for local front-end development.
It lets the example app (and any Flutter app you are prototyping) load
realistic ERP data without waiting for a backend to be ready.

## Run it

From the package root:

```bash
dart run example/mock/mock_server.dart          # listens on 127.0.0.1:8080
dart run example/mock/mock_server.dart 8099     # custom port
```

## Endpoints

| Method | Path | Description |
|---|---|---|
| GET | `/health` | Liveness probe → `{"status":"ok"}` |
| GET | `/api/dashboard/kpis` | Four KPI tiles (title, value, trend) |
| GET | `/api/dashboard/revenue` | Six-month revenue labels + values |
| GET | `/api/dashboard/activity` | Recent activity feed entries |
| GET | `/api/customers` | Paginated, searchable customer rows |
| GET | `/api/customers/:id` | One customer, or 404 |
| POST | `/api/auth/login` | Demo login (`demo@logixa.example` / `demo1234`) |
| GET | `/api/seed` | Row count of the in-memory dataset |

`/api/customers` query parameters: `page` (1-based), `pageSize`, `q`
(case-insensitive search over name, email, city and id), `status`
(`active`, `trial`, `paused`).

## Development conveniences

- **CORS enabled** (`*`) so a Flutter Web build served from another port can
  call the mock server directly.
- **Simulated latency**: send `X-Mock-Latency: 400` on any request to delay the
  response by 400 ms and exercise loading and skeleton states.
- **In-memory dataset**: restart the process (or call `/api/seed`) to reset.

## Point a Flutter app at it

```dart
final uri = Uri.parse('http://127.0.0.1:8080/api/customers?page=1&pageSize=25');
final response = await HttpClient().getUrl(uri);
```

The example app's "Mock API" page (`example/lib/mock_api_page.dart`) does
exactly this and renders the response with design-system widgets.

## Tests

```bash
cd example
flutter test test/mock_server_test.dart
```
