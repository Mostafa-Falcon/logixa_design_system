# LxSecuritySummary

**Category:** Auth & Security  
**Description:** Security posture summary for settings screens.  
**Source:** `lib/src/widgets/lx_auth_security.dart`  

## Usage

```dart
LxSecuritySummary(twoFactorEnabled: true, biometricEnabled: true, passkeyCount: 2, sessionCount: 3)
```

## Public constructor declarations (source extracts)

### `LxSecuritySummary`

```dart
const LxSecuritySummary({
    super.key,
    required this.twoFactorEnabled,
    required this.biometricEnabled,
    required this.passkeyCount,
    required this.sessionCount,
    this.onManageTwoFactor,
    this.onManagePasskeys,
    this.onManageSessions,
    this.title = 'Security',
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_auth_security.dart`](../../lib/src/widgets/lx_auth_security.dart)
