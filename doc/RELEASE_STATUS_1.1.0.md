# Release Status — Logixa Design System 1.1.0

**Status: release candidate.** `1.1.0` builds on the published `1.0.1` (which scored 160/160 on pub.dev) and adds composable page templates, a dependency-free mock API server and one consolidated CI pipeline.

## Current package versions

- Flutter package: `logixa_design_system` `1.1.0`.
- JavaScript core: `@logixa/design-tokens` `1.0.0`.
- React consumer: `@logixa/design-tokens-react` `1.0.0`.
- Next.js showcase: `@logixa/token-showcase` `1.0.0`.
- Portable token schema: `1.0.0` (independent of package versions).

## What ships in 1.1.0

- **Composable page templates** — `LxDashboardPage`, `LxAuthPage` and `LxEnterpriseTablePage<T>` in `lib/src/views/lx_view_templates.dart`, exported from the main entrypoint. Each is a thin composition over the existing primitives, and its reusable parts are public: `LxDashboardParts.kpiRow`, `LxAuthPage.emailField`, `LxAuthPage.passwordField`, `LxDashboardKpi`, `LxAuthFormMode`.
- **Mock API server** — `example/mock/mock_server.dart` (pure `dart:io`, no dependencies): `/health`, `/api/dashboard/kpis`, `/api/dashboard/revenue`, `/api/dashboard/activity`, `/api/customers` (search, status filter, pagination), `/api/customers/:id`, `POST /api/auth/login`, `/api/seed`, CORS on every response and an `X-Mock-Latency` header for simulated delay. Covered by `example/test/mock_server_test.dart` (6 tests) and wired into the example app as `MockApiPage` (`/mock-api`).
- **Consolidated CI** — one `ci.yml` replaces the previous three overlapping workflows: repository integrity, JavaScript core and React adapter tests, a Flutter 3.47/3.50 matrix (format, `--fatal-infos` analyze, tests with coverage, golden baselines, example tests, Web release build, publish dry-run) and a Next.js production build. `publish.yml` is a manual, approval-gated workflow using pub.dev OIDC trusted publishing (`id-token: write`, environment `flutter-release`), with no long-lived token.
- **Release audit** — `scripts/validate_release.py` performs 39 checks, including publish-workflow safety, mock-server routes and test count, and component API reference freshness.
- **Example app** — new "View templates" route (`/templates`) with tabs for the dashboard, auth and enterprise table templates.
- **Fixes** — `LxLineChart` label strip wraps instead of overflowing on narrow panels; `LxEnterpriseTablePage` falls back to a fixed table viewport inside vertical scrollables.
- **Docs** — catalog grows to 135 entries (135 pages, 130 constructors, 5 functions); README and CHANGELOG updated.

## Verification matrix (local)

| Gate | Result |
|------|--------|
| `dart format --set-exit-if-changed` | clean |
| `flutter analyze --fatal-infos` (package + example) | clean |
| Package tests | **317/317** passing |
| Example tests | **23/23** passing |
| JavaScript core tests | **19/19** passing |
| React adapter tests | **7/7** passing |
| `scripts/validate_release.py` | **39/39** checks passed |
| `flutter build web --release` | verified locally |
| Next.js showcase `npm run build` | verified locally (4 static routes) |
| Line coverage | 82.9% (12,269/14,800) |
| `dart pub publish --dry-run` | 0 warnings, 735 KB archive |

## Remaining before tagging 1.1.0

- Obtain a green hosted GitHub Actions run for the Flutter 3.47/3.50 matrix once the repository is pushed to GitHub.
- Confirm the hosted Next.js production build (configured in `ci.yml`) stays green; it passes locally.
- Publish `1.1.0` through `.github/workflows/publish.yml` (manual `workflow_dispatch` on the release tag) or locally with `dart pub publish`.

The 1.0 API surface is unchanged; 1.1.0 is additive (new views, exports and example tooling).
