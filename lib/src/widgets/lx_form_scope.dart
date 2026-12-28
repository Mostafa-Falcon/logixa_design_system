import 'package:flutter/material.dart';

/// Prebuilt validation functions for common form input rules.
abstract class LxFormValidators {
  /// Ensures the string value is not empty or whitespace only.
  static String? Function(String?) required([String? message]) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return message ?? 'هذا الحقل مطلوب';
      }
      return null;
    };
  }

  /// Validates standard email address syntax.
  static String? Function(String?) email([String? message]) {
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return (String? value) {
      if (value == null || value.isEmpty) return null;
      if (!regex.hasMatch(value)) {
        return message ?? 'بريد إلكتروني غير صحيح';
      }
      return null;
    };
  }

  /// Ensures minimum text length constraint.
  static String? Function(String?) minLength(int min, [String? message]) {
    return (String? value) {
      if (value == null || value.isEmpty) return null;
      if (value.length < min) {
        return message ?? 'يجب ألا يقل عن $min أحرف';
      }
      return null;
    };
  }

  /// Ensures maximum text length constraint.
  static String? Function(String?) maxLength(int max, [String? message]) {
    return (String? value) {
      if (value == null || value.isEmpty) return null;
      if (value.length > max) {
        return message ?? 'يجب ألا يتجاوز $max حرفاً';
      }
      return null;
    };
  }

  /// Ensures numeric characters only.
  static String? Function(String?) numeric([String? message]) {
    return (String? value) {
      if (value == null || value.isEmpty) return null;
      if (double.tryParse(value) == null) {
        return message ?? 'يرجى إدخال أرقام فقط';
      }
      return null;
    };
  }

  /// Validates international or local phone numbers.
  static String? Function(String?) phone([String? message]) {
    final regex = RegExp(r'^\+?[0-9]{8,15}$');
    return (String? value) {
      if (value == null || value.isEmpty) return null;
      final clean = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
      if (!regex.hasMatch(clean)) {
        return message ?? 'رقم هاتف غير صحيح';
      }
      return null;
    };
  }

  /// Chains multiple validators together, returning the first failing error message.
  static String? Function(T?) compose<T>(
    List<String? Function(T?)> validators,
  ) {
    return (T? value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }
}

/// Reactive form state controller managing values, field errors, touched states,
/// validation, and submission for complex forms.
class LxFormController extends ChangeNotifier {
  LxFormController({Map<String, dynamic>? initialValues})
    : _initialValues = Map<String, dynamic>.from(
        initialValues ?? <String, dynamic>{},
      ),
      _values = Map<String, dynamic>.from(initialValues ?? <String, dynamic>{});

  final Map<String, dynamic> _initialValues;
  final Map<String, dynamic> _values;
  final Map<String, String?> _errors = <String, String?>{};
  final Map<String, bool> _touched = <String, bool>{};
  final Map<String, String? Function(dynamic)> _validators =
      <String, String? Function(dynamic)>{};

  /// Map of current form field values.
  Map<String, dynamic> get values => Map<String, dynamic>.unmodifiable(_values);

  /// Map of current field validation error messages.
  Map<String, String?> get errors => Map<String, String?>.unmodifiable(_errors);

  /// True when all registered fields have zero validation errors.
  bool get isValid => _errors.values.every((error) => error == null);

  /// True when any field value differs from its initial value.
  bool get isDirty {
    for (final entry in _values.entries) {
      if (_initialValues[entry.key] != entry.value) return true;
    }
    return false;
  }

  /// Register a field with an optional initial value and validator.
  void registerField<T>(
    String name, {
    T? initialValue,
    String? Function(T?)? validator,
  }) {
    if (initialValue != null && !_values.containsKey(name)) {
      _initialValues[name] = initialValue;
      _values[name] = initialValue;
    }
    if (validator != null) {
      _validators[name] = (dynamic val) => validator(val as T?);
    }
  }

  /// Unregister a field when unmounted.
  void unregisterField(String name) {
    _validators.remove(name);
    _errors.remove(name);
    _touched.remove(name);
  }

  /// Set the value for a specific field and optionally run its validator.
  void setValue(String name, dynamic value, {bool validate = false}) {
    if (_values[name] == value) return;
    _values[name] = value;
    _touched[name] = true;
    if (validate) {
      validateField(name);
    } else {
      notifyListeners();
    }
  }

  /// Retrieve the current typed value of a field.
  T? getValue<T>(String name) {
    return _values[name] as T?;
  }

  /// Set explicit error for a field.
  void setError(String name, String? error) {
    if (_errors[name] == error) return;
    _errors[name] = error;
    notifyListeners();
  }

  /// Get the current error message of a field.
  String? getError(String name) {
    return _errors[name];
  }

  /// Set touched status for a field.
  void setTouched(String name, bool touched) {
    if (_touched[name] == touched) return;
    _touched[name] = touched;
    notifyListeners();
  }

  /// Check if a field has been touched.
  bool isTouched(String name) {
    return _touched[name] ?? false;
  }

  /// Run validator for a single field and update error state.
  bool validateField(String name) {
    final validator = _validators[name];
    if (validator == null) return true;

    final error = validator(_values[name]);
    _errors[name] = error;
    notifyListeners();
    return error == null;
  }

  /// Run all registered validators, update error states, and return true if valid.
  bool validate() {
    var valid = true;
    for (final entry in _validators.entries) {
      final error = entry.value(_values[entry.key]);
      _errors[entry.key] = error;
      _touched[entry.key] = true;
      if (error != null) {
        valid = false;
      }
    }
    notifyListeners();
    return valid;
  }

  /// Reset all fields to initial values and clear errors/touched state.
  void reset() {
    _values.clear();
    _values.addAll(_initialValues);
    _errors.clear();
    _touched.clear();
    notifyListeners();
  }
}

/// InheritedWidget providing descendant widgets access to [LxFormController].
class LxFormScope extends InheritedNotifier<LxFormController> {
  const LxFormScope({
    required LxFormController super.notifier,
    required super.child,
    super.key,
    this.onSubmit,
  });

  final void Function(Map<String, dynamic> values)? onSubmit;

  /// Access the nearest [LxFormController] in the widget tree.
  static LxFormController? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<LxFormScope>()?.notifier;
  }
}
