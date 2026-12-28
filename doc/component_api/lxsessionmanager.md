# LxSessionManager

**Category:** Auth & Security  
**Description:** Signed-in device list with revoke actions.  
**Source:** `lib/src/widgets/lx_auth_security.dart`  

## Usage

```dart
LxSessionManager(sessions: sessions, onRevoke: revoke)
```

## Public constructor declarations (source extracts)

### `LxSessionManager`

```dart
const LxSessionManager({
    super.key,
    required this.sessions,
    required this.onRevoke,
    this.onRevokeOthers,
    this.title = 'Active sessions',
    this.subtitle,
    this.maxHeight,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_auth_security.dart`](../../lib/src/widgets/lx_auth_security.dart)
