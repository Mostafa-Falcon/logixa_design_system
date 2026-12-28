# QA closure report — 0.17.0-dev.15

## Scope

This snapshot adds repository-level release-integrity validation and corrects documentation claims about offline typography and the Visual Engine. It is a development snapshot, not a stable release.

## Changes

- Added `scripts/validate_release.py` and a dedicated `repository-audit` CI job.
- The audit validates package version identity, changelog/README alignment, relative Dart import/export/part targets, main entrypoint exports, all component catalog source references, JavaScript package version alignment, `.pubignore` boundaries, and unresolved production markers.
- Corrected README typography guidance: Google Fonts runtime fetching can require internet; offline apps must register local font assets and disable runtime fetching.
- Clarified that visual depth, lighting, glass and parallax are composited UI effects, not a real-time 3D scene renderer.

## Verification performed in this environment (latest snapshot, 0.17.0-dev.15)

The table below was refreshed after the 0.17.0 domain modules were added; earlier rows that read “Not run” were superseded by local SDK runs on Flutter 3.50.2 / Dart 3.14.2.

| Check | Result | Evidence |
|---|---|---|
| Repository static release audit | Passed | 26/26 checks; 146 Dart files scanned, 108 public entrypoint exports and 105 catalog source files verified |
| JavaScript token core | Passed | 18/18 Node tests |
| React token adapter | Passed | 6/6 Node tests with local core package linked |
| JavaScript syntax | Passed | `node --check` for both package entrypoints |
| npm package dry-run | Passed | Core and React packages |
| ZIP integrity | Passed | Final archive contains 304 entries and no cache/build directories or compiled binaries; `ZipFile.testzip()` returned clean. |
| Dart formatting | Passed | `dart format --set-exit-if-changed` on `lib test example/lib example/test`: 146 files, 0 changed |
| Flutter analyzer | Passed | `flutter analyze --fatal-infos`: No issues found |
| Flutter package tests | Passed | 167/167 tests (101 historical + 31 in `test/extended_modules_test.dart` + 35 in `test/domain_modules_test.dart`) |
| Example tests | Passed | 13/13 tests |
| Flutter Web release build | Not run | Requires a full web toolchain run outside this snapshot |
| Next.js production build | Not run | Dependencies/build environment not verified in this run |
| Golden and accessibility review | Open | Requires Flutter runtime, browser and assistive-technology verification |

## Release decision

Do not publish as Stable. The static repository audit and JavaScript unit tests pass, but Flutter/Dart execution, Next.js browser validation, golden review, accessibility verification and downstream integration remain mandatory release gates.
