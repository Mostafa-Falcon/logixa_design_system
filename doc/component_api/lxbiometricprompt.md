# LxBiometricPrompt

**Category:** Auth & Security  
**Description:** Animated biometric scan ring with retry and fallback.  
**Source:** `lib/src/widgets/lx_auth_security.dart`  

## Usage

```dart
LxBiometricPrompt(status: status, onRetry: retry)
```

## Public constructor declarations (source extracts)

### `LxBiometricPrompt`

```dart
const LxBiometricPrompt({
    super.key,
    required this.status,
    required this.onRetry,
    this.onFallback,
    this.title = 'Biometric sign-in',
    this.message = 'Verify it is you to continue',
    this.fallbackLabel = 'Use another method',
    this.icon = Icons.fingerprint_rounded,
    this.compact = false,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_auth_security.dart`](../../lib/src/widgets/lx_auth_security.dart)
