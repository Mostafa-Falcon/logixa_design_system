# LxOnboardingCarousel

**Category:** Application Patterns  
**Description:** Walkthrough carousel with indicators and finish action.  
**Source:** `lib/src/widgets/lx_app_templates.dart`  

## Usage

```dart
LxOnboardingCarousel(pages: pages, onFinished: done)
```

## Public constructor declarations (source extracts)

### `LxOnboardingCarousel`

```dart
const LxOnboardingCarousel({
    super.key,
    required this.pages,
    required this.onFinished,
    this.onPageChanged,
    this.finishLabel = 'Get started',
    this.nextLabel = 'Next',
    this.skipLabel = 'Skip',
    this.allowSkip = true,
    this.initialIndex = 0,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_app_templates.dart`](../../lib/src/widgets/lx_app_templates.dart)
