# LxStepper

**Category:** Navigation  
**Description:** Multi-step progress indicator with clickable steps, animated connectors and error/skipped states.  
**Source:** `lib/src/widgets/lx_stepper.dart`  

## Usage

```dart
LxStepper(currentIndex: step, onStepTapped: select, steps: steps)
```

## Public constructor declarations (source extracts)

### `LxStepper`

```dart
const LxStepper({
    super.key,
    required this.steps,
    this.currentIndex = 0,
    this.onStepTapped,
    this.axis = Axis.horizontal,
    this.connectorColor,
    this.activeColor,
    this.completedColor,
    this.errorColor,
    this.showSubtitle = true,
    this.compact = false,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_stepper.dart`](../../lib/src/widgets/lx_stepper.dart)
