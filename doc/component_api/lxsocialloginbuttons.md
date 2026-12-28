# LxSocialLoginButtons

**Category:** Auth & Security  
**Description:** Brand-aware social provider sign-in buttons.  
**Source:** `lib/src/widgets/lx_auth_security.dart`  

## Usage

```dart
LxSocialLoginButtons(onSelected: onProvider)
```

## Public constructor declarations (source extracts)

### `LxSocialLoginButtons`

```dart
const LxSocialLoginButtons({
    super.key,
    required this.onSelected,
    this.providers = const <LxSocialProvider>[
      LxSocialProvider.google,
      LxSocialProvider.apple,
      LxSocialProvider.microsoft,
    ],
    this.columns = 1,
    this.loadingProvider,
    this.enabled = true,
    this.showLabels = true,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_auth_security.dart`](../../lib/src/widgets/lx_auth_security.dart)
