# LxSpecializedInputs

**Category:** Forms  
**Description:** Purpose-built input controls for common business data.  
**Source:** `lib/src/widgets/lx_specialized_inputs.dart`  

## Usage

```dart
Specialized input widgets
```

## Public constructor declarations (source extracts)

### `LxCurrencyInput`

```dart
const LxCurrencyInput({
    super.key,
    required this.label,
    this.controller,
    this.currency = 'ج.م',
    this.hint = '0.00',
    this.onChanged,
    this.validator,
    this.enabled = true,
  })
```

### `LxPhoneInput`

```dart
const LxPhoneInput({
    super.key,
    this.label = 'رقم الهاتف',
    this.controller,
    this.countryCode = '+20',
    this.hint = '10XXXXXXXX',
    this.onChanged,
    this.validator,
  })
```

### `LxTimePickerField`

```dart
const LxTimePickerField({
    super.key,
    required this.label,
    required this.onChanged,
    this.value,
    this.hint = 'اختر الوقت',
  })
```

### `LxRangeSliderField`

```dart
const LxRangeSliderField({
    super.key,
    required this.label,
    required this.values,
    required this.min,
    required this.max,
    required this.onChanged,
    this.unit = '',
    this.divisions,
  })
```

### `LxSliderField`

```dart
const LxSliderField({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.unit = '',
    this.divisions,
    this.fractionDigits = 0,
  })
```

### `LxNumberStepperField`

```dart
const LxNumberStepperField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 999999,
    this.step = 1,
    this.unit,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_specialized_inputs.dart`](../../lib/src/widgets/lx_specialized_inputs.dart)
