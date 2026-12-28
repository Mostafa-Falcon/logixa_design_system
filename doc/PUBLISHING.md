# Package Publishing & Release Checklist

> Step-by-step guide for validating and releasing `logixa_design_system` to [pub.dev](https://pub.dev).

## Pre-release Verification

Run the full quality gate sequence from the package root:

```bash
# 1. Fetch dependencies
flutter pub get

# 2. Run static analysis
flutter analyze

# 3. Run unit and widget tests
flutter test

# 4. Check example app
cd example
flutter pub get
flutter analyze
cd ..

# 5. Perform pub dry run
dart pub publish --dry-run
```

## Quality Checklist

- [ ] All package widget, unit, golden and example checks pass.
- [ ] Static analyzer reports 0 warnings and 0 errors (`flutter analyze` clean).
- [ ] `CHANGELOG.md` reflects all new features, bug fixes, and breaking changes.
- [ ] `README.md` reflects accurate installation version and feature list.
- [ ] `pubspec.yaml` version matches `CHANGELOG.md`.
- [ ] All documentation links in `README.md` point to existing files in `doc/`.
- [ ] Example app analyzes cleanly and the web showcase builds.
- [ ] Theme JSON schema and migration behavior are documented and tested.
- [ ] CI quality-gate workflow passes on the declared minimum Flutter SDK.
