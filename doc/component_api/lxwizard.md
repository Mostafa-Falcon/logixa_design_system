# LxWizard

**Category:** Application Patterns  
**Description:** Multi-step wizard with validation and optional steps.  
**Source:** `lib/src/widgets/lx_app_templates.dart`  

## Usage

```dart
LxWizard(steps: steps, onComplete: done)
```

## Public constructor declarations (source extracts)

### `LxWizard`

```dart
const LxWizard({
    super.key,
    required this.steps,
    required this.onComplete,
    this.onCancel,
    this.onStepChanged,
    this.onBackWithFab,
    this.onValidate,
    this.onSkip,
    this.cancelLabel = 'Cancel',
    this.nextLabel = 'Next',
    this.backLabel = 'Back',
    this.finishLabel = 'Finish',
    this.skipLabel = 'Skip',
    this.initialStep = 0,
    this.showStepNumbers = true,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_app_templates.dart`](../../lib/src/widgets/lx_app_templates.dart)
