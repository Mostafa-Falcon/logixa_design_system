# Flutter QA closure report — 0.17.0-dev.14

## Scope

This patch addresses the compile/analyzer diagnostics supplied with the 0.17.0-dev.10 workspace. It does not claim a Stable release.

## Follow-up fixes applied from the next analyzer report

- Replaced both unsupported `SemanticsNode.hasAction` calls with `getSemanticsData().hasAction(...)`.
- Removed redundant casts after adapter type checks and switched internal token adapter references to package imports.
- Qualified the `LxTokenDocument.fromJson` documentation reference.

The supplied follow-up analyzer report contains **2 errors, 0 warnings, and 162 informational lints**. The two errors from that report are addressed in this snapshot. A subsequent report still identified two nullable receiver errors in optional theme-profile persistence; dev.13 replaces the previous promotion approach with a nullable typed switch-pattern result and an explicit absence guard. Re-run the analyzer to confirm closure. The informational items are cleanup recommendations and should be rechecked with the actual analyzer before release.

## Source fixes applied

- Theme profile parsing now captures the validated JSON map before nested readers access it.
- Theme profile storage calls are made through the explicitly checked profile adapter.
- Token schema migration calls the `LxTokenDocument.fromJson` factory explicitly.
- Scroll reveal now computes visibility from the measured intersection ratio and threshold.
- Motion choreography imports the preset enum it consumes.
- Theme Studio imports the `LxSurfaceStyle` declaration.
- Tree node defaults no longer declare a const list with a generic type parameter.
- Visual widgets and their tests import `PointerDeviceKind` from Flutter gestures.
- `LxAnimatedGradient` and `LxPulse` no longer evaluate non-constant collection/Duration expressions in const constructor assertions; their runtime constraints are validated when their state initializes.
- Accessibility tests use `WidgetTester.ensureSemantics` and `getSemantics` with the semantic enums from `dart:ui`.
- Token document tests import Flutter Material symbols; example tests import the design-system package and configure `TestFlutterView` through its current properties.
- Generic tree test fixture is non-const to avoid generic const inference mismatch.

## Verification status

| Check | Status | Evidence / limitation |
|---|---|---|
| ZIP extraction and source inspection | Passed | Original archive extracted and inspected. |
| JavaScript token core tests | Passed | 15/15 tests passed on Node.js 22.16.0. |
| React adapter tests | Passed | 6/6 tests passed with the local workspace package linked; re-run during this follow-up. |
| JavaScript syntax and package dry runs | Passed | Core and React entrypoints passed `node --check`; both packages passed `npm pack --dry-run`. |
| Dart formatting | Not run | Flutter/Dart SDK is not installed in this environment. |
| `flutter analyze` | Not run | Flutter/Dart SDK is not installed in this environment. |
| Package `flutter test` | Not run | Flutter/Dart SDK is not installed in this environment. |
| Example `flutter test` | Not run | Flutter/Dart SDK is not installed in this environment. |
| Flutter Web build | Not run | Flutter/Dart SDK is not installed in this environment. |
| TalkBack / VoiceOver / keyboard audit | Not run | Requires supported runtime devices and manual verification. |
| Golden baselines | Not approved | Must be generated and reviewed on the supported Flutter toolchain. |

## Release gate

Do not publish this development snapshot as Stable until formatting, analyzer, package tests, example tests, Flutter Web build, golden review, and manual accessibility checks pass on the declared minimum and current supported Flutter versions.


## Follow-up: dev.13

- Reworked optional profile-adapter resolution using a Dart type-pattern switch, avoiding invocation on a nullable `LxThemeStorageAdapter?` and avoiding unchecked casts.
- The latest supplied report had 2 errors, 0 warnings and 162 info diagnostics. The two errors are addressed in source; a fresh analyzer run is required to confirm the result.
- This change is source-reviewed only; Flutter analyzer/test execution remains pending because the SDK is unavailable in the build environment.


## Follow-up: CI and JavaScript revalidation

- Added `.github/workflows/quality-gates.yml` with Flutter 3.47.0 / 3.50.0 package and example gates, Flutter Web release build, publication dry-run, JavaScript core/React tests, and Next.js showcase production build.
- Re-ran JavaScript token core tests: 15/15 passed; syntax check and npm pack dry-run passed.
- Re-ran React adapter tests with the local token-core workspace package linked: 6/6 passed; syntax check and npm pack dry-run passed.
- The workflow has been authored but no hosted CI run has been observed; its jobs are not yet considered passed.
- Flutter/Dart SDK remains unavailable in this environment, so Flutter analyzer, formatter, package/example tests, and Web build remain unverified.


## Follow-up: CI and JavaScript revalidation

- Added `.github/workflows/quality-gates.yml` with Flutter 3.47.0 / 3.50.0 package and example gates, Flutter Web release build, publication dry-run, JavaScript core/React tests, and Next.js showcase production build.
- Re-ran JavaScript token core tests: 15/15 passed; syntax check and npm pack dry-run passed.
- Re-ran React adapter tests with the local token-core workspace package linked: 6/6 passed; syntax check and npm pack dry-run passed.
- Static source audit: 125 relative Dart directives and 95 main-entry export targets; no missing targets found.
- The workflow has been authored but no hosted CI run has been observed; its jobs are not yet considered passed.
- Flutter/Dart SDK remains unavailable in this environment, so Flutter analyzer, formatter, package/example tests, and Web build remain unverified.
