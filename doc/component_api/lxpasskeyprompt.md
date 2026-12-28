# LxPasskeyPrompt

**Category:** Auth & Security  
**Description:** Passkey sign-in card with verified state.  
**Source:** `lib/src/widgets/lx_auth_security.dart`  

## Usage

```dart
LxPasskeyPrompt(onContinue: continueFn)
```

## Public constructor declarations (source extracts)

### `LxPasskeyPrompt`

```dart
const LxPasskeyPrompt({
    super.key,
    required this.onContinue,
    this.onCancel,
    this.title = 'Sign in with a passkey',
    this.description = 'Use your fingerprint, face, or screen lock to sign in without a password.',
    this.buttonLabel = 'Continue with passkey',
    this.verified = false,
    this.loading = false,
    this.compact = false,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_auth_security.dart`](../../lib/src/widgets/lx_auth_security.dart)
