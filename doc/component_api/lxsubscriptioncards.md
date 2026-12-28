# LxSubscriptionCards

**Category:** Application Patterns  
**Description:** Subscription pricing tiers with recommended highlight.  
**Source:** `lib/src/widgets/lx_app_templates.dart`  

## Usage

```dart
LxSubscriptionCards(plans: plans, selectedId: id, onSelect: select)
```

## Public constructor declarations (source extracts)

### `LxSubscriptionCards`

```dart
const LxSubscriptionCards({
    super.key,
    required this.plans,
    required this.selectedId,
    required this.onSelect,
    this.columns = 3,
    this.billingToggle,
    this.accentColor,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_app_templates.dart`](../../lib/src/widgets/lx_app_templates.dart)
