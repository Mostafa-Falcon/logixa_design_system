# Flutter QA closure report — 0.17.0-dev.12

## Scope

This patch addresses the compile/analyzer diagnostics supplied with the 0.17.0-dev.10 workspace. It does not claim a Stable release.

## Follow-up fixes applied from the next analyzer report

- Replaced both unsupported `SemanticsNode.hasAction` calls with `getSemanticsData().hasAction(...)`.
- Removed redundant casts after adapter type checks and switched internal token adapter references to package imports.
- Qualified the `LxTokenDocument.fromJson` documentation reference.

The supplied follow-up analyzer report contains **2 errors, 0 warnings, and 172 informational lints**. The two errors are addressed in this snapshot. The informational items are cleanup recommendations and should be rechecked with the actual analyzer before release.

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
| React adapter tests | Passed | 6/6 tests passed with the local workspace package linked. |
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
