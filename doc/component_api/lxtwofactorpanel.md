# LxTwoFactorPanel

**Category:** Auth & Security  
**Description:** Two-factor step with OTP input, expiry and security key.  
**Source:** `lib/src/widgets/lx_auth_security.dart`  

## Usage

```dart
LxTwoFactorPanel(onVerify: verify)
```

## Public constructor declarations (source extracts)

### `LxTwoFactorPanel`

```dart
const LxTwoFactorPanel({
    super.key,
    required this.onVerify,
    this.onUseRecoveryCode,
    this.onUseAnotherMethod,
    this.onResend,
    this.title = 'Two-factor authentication',
    this.message = 'Enter the 6-digit code from your authenticator app.',
    this.codeLength = 6,
    this.verifying = false,
    this.errorMessage,
    this.expiresIn,
    this.resendSeconds,
    this.onSecurityKey,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_auth_security.dart`](../../lib/src/widgets/lx_auth_security.dart)
