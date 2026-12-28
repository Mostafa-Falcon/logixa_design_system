# LxPermissionPrompt

**Category:** Application Patterns  
**Description:** Permission request card with contextual actions.  
**Source:** `lib/src/widgets/lx_app_templates.dart`  

## Usage

```dart
LxPermissionPrompt(title: "Notifications", description: "...", icon: Icons.notifications, state: state, onRequest: request)
```

## Public constructor declarations (source extracts)

### `LxPermissionPrompt`

```dart
const LxPermissionPrompt({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.state,
    required this.onRequest,
    this.onOpenSettings,
    this.optionalLabel = 'Optional',
    this.showOptionalLabel = false,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_app_templates.dart`](../../lib/src/widgets/lx_app_templates.dart)
