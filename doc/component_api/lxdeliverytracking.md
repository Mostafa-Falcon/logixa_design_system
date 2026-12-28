# LxDeliveryTracking

**Category:** Maps & Logistics  
**Description:** Delivery status and tracking presentation.  
**Source:** `lib/src/widgets/lx_delivery_tracking.dart`  

## Usage

```dart
LxDeliveryTracking(...)
```

## Public constructor declarations (source extracts)

### `LxDeliveryStep`

```dart
const LxDeliveryStep({
    required this.title,
    this.subtitle,
    this.time,
    this.completed = false,
    this.active = false,
    this.icon,
  })
```

### `LxDeliveryTimeline`

```dart
const LxDeliveryTimeline({super.key, required this.steps})
```

### `LxDriverCard`

```dart
const LxDriverCard({
    super.key,
    required this.name,
    required this.vehicleLabel,
    this.rating,
    this.etaLabel,
    this.isOnline = true,
    this.onCallTap,
    this.onChatTap,
  })
```

### `LxTripTimeline`

```dart
const LxTripTimeline({super.key, required this.nodes})
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_delivery_tracking.dart`](../../lib/src/widgets/lx_delivery_tracking.dart)
