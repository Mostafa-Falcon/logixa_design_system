import 'dart:async';

import 'package:flutter/material.dart';

/// Prebuilt validation functions for common form input rules.
///
/// Every validator treats `null` and empty strings as "no value" and returns
/// `null` (valid), so an optional field stays optional. Chain [required] in
/// [LxFormValidators.compose] when a value must be present.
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

  /// Practical email syntax check.
  ///
  /// Accepts any TLD length of two or more letters, so long domains such as
  /// `name@company.technology` and `user@sub.domain.co` pass. A regular
  /// expression cannot prove a mailbox exists; confirm ownership with a
  /// verification message or code before trusting the address.
  static String? Function(String?) email([String? message]) {
    final regex = RegExp(
      r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$",
    );
    return (String? value) {
      if (value == null || value.isEmpty) return null;
      final candidate = value.trim();
      // Require a dot-separated domain and an alphabetic TLD of 2+ letters,
      // without restricting the TLD to the legacy 2-4 characters.
      final at = candidate.lastIndexOf('@');
      final domain = at < 0 ? '' : candidate.substring(at + 1);
      final lastDot = domain.lastIndexOf('.');
      final tld = lastDot < 0 ? '' : domain.substring(lastDot + 1);
      final tldValid = RegExp(r'^[A-Za-z]{2,}$').hasMatch(tld);
      if (candidate.length > 254 ||
          candidate.contains('..') ||
          !tldValid ||
          !regex.hasMatch(candidate)) {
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

  /// Ensures the value parses as any finite number.
  static String? Function(String?) numeric([String? message]) {
    return (String? value) {
      if (value == null || value.isEmpty) return null;
      final parsed = double.tryParse(value.trim());
      if (parsed == null || !parsed.isFinite) {
        return message ?? 'يرجى إدخال أرقام فقط';
      }
      return null;
    };
  }

  /// Ensures the value is a whole number such as `42` or `-7`.
  ///
  /// Accepts an optional leading sign and no decimal part.
  static String? Function(String?) integer([String? message]) {
    final regex = RegExp(r'^[+-]?\d+$');
    return (String? value) {
      if (value == null || value.trim().isEmpty) return null;
      if (!regex.hasMatch(value.trim())) {
        return message ?? 'يرجى إدخال عدد صحيح';
      }
      return null;
    };
  }

  /// Ensures the value is a decimal number with at most [maxDecimals] digits
  /// after the separator. [minDecimals] can require a fixed scale.
  static String? Function(String?) decimal({
    int minDecimals = 0,
    int maxDecimals = 2,
    String? message,
  }) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) return null;
      final normalized = value.trim().replaceAll(',', '');
      if (!RegExp(r'^[+-]?\d+(\.\d+)?$').hasMatch(normalized)) {
        return message ?? 'يرجى إدخال رقم عشري صحيح';
      }
      final dot = normalized.indexOf('.');
      final fraction = dot < 0 ? '' : normalized.substring(dot + 1);
      if (fraction.length < minDecimals || fraction.length > maxDecimals) {
        return message ?? 'يجب ألا يتجاوز العدد $maxDecimals خانة عشرية';
      }
      return null;
    };
  }

  /// Ensures the value is a number strictly greater than zero.
  static String? Function(String?) positive([String? message]) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) return null;
      final parsed = double.tryParse(value.trim());
      if (parsed == null || !parsed.isFinite || parsed <= 0) {
        return message ?? 'يجب أن تكون القيمة أكبر من صفر';
      }
      return null;
    };
  }

  /// Ensures the value is a number strictly less than zero.
  static String? Function(String?) negative([String? message]) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) return null;
      final parsed = double.tryParse(value.trim());
      if (parsed == null || !parsed.isFinite || parsed >= 0) {
        return message ?? 'يجب أن تكون القيمة أقل من صفر';
      }
      return null;
    };
  }

  /// Ensures the value fits within inclusive [min] and [max] bounds.
  static String? Function(String?) range({
    num? min,
    num? max,
    String? message,
  }) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) return null;
      final parsed = double.tryParse(value.trim());
      if (parsed == null || !parsed.isFinite) {
        return message ?? 'يرجى إدخال رقم صحيح';
      }
      if ((min != null && parsed < min) || (max != null && parsed > max)) {
        return message ?? 'القيمة خارج النطاق المسموح';
      }
      return null;
    };
  }

  /// Validates a monetary amount with optional currency symbol and thousands
  /// separators. Rejects more decimals than [maxDecimals] (default 2).
  static String? Function(String?) currency({
    int maxDecimals = 2,
    bool allowNegative = false,
    String? message,
  }) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) return null;
      var normalized = value
          .trim()
          .replaceAll(RegExp(r'[,\u066C\u060C]'), '')
          .replaceAll(
            RegExp(r'(ر\.?\s?س|ج\.?\s?م|USD|EGP|SAR|AED|EUR|GBP|\$)'),
            '',
          )
          .replaceAll(RegExp(r'\s'), '');
      if (!allowNegative) {
        if (normalized.startsWith('-')) {
          return message ?? 'المبلغ لا يمكن أن يكون سالباً';
        }
        normalized = normalized.replaceFirst(RegExp(r'^\+'), '');
      }
      if (!RegExp(r'^[+-]?\d+(\.\d+)?$').hasMatch(normalized)) {
        return message ?? 'مبلغ غير صحيح';
      }
      final dot = normalized.indexOf('.');
      final fraction = dot < 0 ? '' : normalized.substring(dot + 1);
      if (fraction.length > maxDecimals) {
        return message ?? 'يجب ألا يتجاوز المبلغ $maxDecimals خانة عشرية';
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

/// Deep value equality used for dirty tracking and change detection.
///
/// Lists, sets, maps and iterables are compared element by element, so
/// returning a field to its original list or map value clears the dirty flag.
bool lxDeepEquals(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null) return false;
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!lxDeepEquals(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Set && b is Set) {
    if (a.length != b.length) return false;
    // Sets are unordered; every element of [a] must have a deep match in [b].
    final unmatched = b.toList();
    for (final item in a) {
      final index = unmatched.indexWhere((Object? e) => lxDeepEquals(item, e));
      if (index < 0) return false;
      unmatched.removeAt(index);
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (!b.containsKey(entry.key)) return false;
      if (!lxDeepEquals(entry.value, b[entry.key])) return false;
    }
    return true;
  }
  return a == b;
}

/// Reactive form state controller managing values, field errors, touched states,
/// validation, and submission for complex forms.
///
/// Supports synchronous validators, optional async validators with stale
/// result cancellation, deep dirty tracking for list/map values, and nested
/// field names (e.g. `address.city`).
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
  final Map<String, bool> _validating = <String, bool>{};
  final Map<String, String? Function(dynamic)> _validators =
      <String, String? Function(dynamic)>{};
  final Map<String, Future<String?> Function(dynamic)> _asyncValidators =
      <String, Future<String?> Function(dynamic)>{};

  /// Monotonic token per field so late async results from an older value are
  /// ignored instead of overwriting the newest validation state.
  final Map<String, int> _asyncTokens = <String, int>{};
  int _tokenSeed = 0;
  bool _disposed = false;

  /// Map of current form field values.
  Map<String, dynamic> get values => Map<String, dynamic>.unmodifiable(_values);

  /// Map of current field validation error messages.
  Map<String, String?> get errors => Map<String, String?>.unmodifiable(_errors);

  /// True when all registered fields have zero validation errors.
  bool get isValid => _errors.values.every((error) => error == null);

  /// True while any field has an async validation request in flight.
  bool get isValidating => _validating.values.any((bool v) => v);

  /// True when any field value differs from its initial value (deep compare).
  bool get isDirty {
    for (final entry in _values.entries) {
      if (!lxDeepEquals(_initialValues[entry.key], entry.value)) return true;
    }
    return false;
  }

  /// True when the field currently has an in-flight async validation.
  bool isFieldValidating(String name) => _validating[name] ?? false;

  /// Register a field with an optional initial value and validator.
  ///
  /// Registering the same field twice (e.g. a rebuilt form section) keeps the
  /// current value and only replaces the validators, so re-registration never
  /// resets user input.
  void registerField<T>(
    String name, {
    T? initialValue,
    String? Function(T?)? validator,
    Future<String?> Function(T?)? asyncValidator,
  }) {
    if (initialValue != null && !_values.containsKey(name)) {
      _initialValues[name] = initialValue;
      _values[name] = initialValue;
    }
    if (validator != null) {
      _validators[name] = (dynamic val) => validator(val as T?);
    }
    if (asyncValidator != null) {
      _asyncValidators[name] = (dynamic val) => asyncValidator(val as T?);
    }
  }

  /// Unregister a field when unmounted.
  ///
  /// Pending async validation for the field is cancelled by bumping its token.
  void unregisterField(String name) {
    _validators.remove(name);
    _asyncValidators.remove(name);
    _errors.remove(name);
    _touched.remove(name);
    _validating.remove(name);
    _asyncTokens[name] = ++_tokenSeed;
  }

  /// Set the value for a specific field and optionally run its validator.
  ///
  /// When the field has an async validator it is re-run automatically and any
  /// older in-flight result is discarded.
  void setValue(String name, dynamic value, {bool validate = false}) {
    if (lxDeepEquals(_values[name], value)) return;
    _values[name] = value;
    _touched[name] = true;
    if (validate) {
      validateField(name);
    } else if (_asyncValidators.containsKey(name)) {
      _runAsync(name);
    } else {
      _notify();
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
    _notify();
  }

  /// Get the current error message of a field.
  String? getError(String name) {
    return _errors[name];
  }

  /// Set touched status for a field.
  void setTouched(String name, bool touched) {
    if (_touched[name] == touched) return;
    _touched[name] = touched;
    _notify();
  }

  /// Check if a field has been touched.
  bool isTouched(String name) {
    return _touched[name] ?? false;
  }

  /// Run validator for a single field and update error state.
  ///
  /// A synchronous validator always wins. Without one, a registered async
  /// validator is started and its result is applied asynchronously; the method
  /// returns true optimistically until that result arrives.
  bool validateField(String name) {
    final validator = _validators[name];
    if (validator == null) {
      if (_asyncValidators.containsKey(name)) {
        unawaited(_runAsync(name));
        return true;
      }
      return true;
    }

    final error = validator(_values[name]);
    _errors[name] = error;
    _notify();
    return error == null;
  }

  /// Run all registered validators, update error states, and return true if
  /// all synchronous validators pass.
  ///
  /// Async validators registered on fields without a synchronous validator
  /// are started in parallel; use [validateAsync] to await their outcome.
  bool validate() {
    var valid = true;
    final pendingAsync = <String>[];
    for (final entry in _validators.entries) {
      final error = entry.value(_values[entry.key]);
      _errors[entry.key] = error;
      _touched[entry.key] = true;
      if (error != null) {
        valid = false;
      }
    }
    for (final name in _asyncValidators.keys) {
      _touched[name] = true;
      if (!_validators.containsKey(name)) pendingAsync.add(name);
    }
    for (final name in pendingAsync) {
      unawaited(_runAsync(name));
    }
    _notify();
    return valid;
  }

  /// Runs synchronous validators, then awaits every async validator, and
  /// returns true only when all of them pass.
  Future<bool> validateAsync() async {
    var valid = true;
    final asyncNames = <String>[];
    for (final entry in _validators.entries) {
      final error = entry.value(_values[entry.key]);
      _errors[entry.key] = error;
      _touched[entry.key] = true;
      if (error != null) valid = false;
    }
    for (final name in _asyncValidators.keys) {
      _touched[name] = true;
      // Do not hit the backend for a value that already failed locally.
      if (!_validators.containsKey(name) || _errors[name] == null) {
        asyncNames.add(name);
      }
    }
    if (asyncNames.isEmpty) {
      _notify();
      return valid;
    }
    final results = await Future.wait(<Future<bool>>[
      for (final name in asyncNames) _runAsync(name),
    ]);
    if (_disposed) return false;
    return valid && results.every((bool ok) => ok);
  }

  /// Executes the async validator of [name] and applies its result only when
  /// the value has not changed and the controller is still alive.
  Future<bool> _runAsync(String name) async {
    final validator = _asyncValidators[name];
    if (validator == null) return true;
    final token = ++_tokenSeed;
    _asyncTokens[name] = token;
    final value = _values[name];
    _validating[name] = true;
    _notify();
    String? error;
    try {
      error = await validator(value);
    } on Object {
      error = 'تعذر التحقق من القيمة الآن';
    }
    // A newer value, a newer validation, an unregister or a dispose won.
    if (_disposed || _asyncTokens[name] != token) return error == null;
    _validating[name] = false;
    _errors[name] = error;
    _notify();
    return error == null;
  }

  /// Reset all fields to initial values and clear errors/touched state.
  ///
  /// Any in-flight async validation is cancelled so it cannot repopulate an
  /// error after the reset.
  void reset() {
    for (final name in _asyncTokens.keys) {
      _asyncTokens[name] = ++_tokenSeed;
    }
    _validating.clear();
    _values.clear();
    _values.addAll(_initialValues);
    _errors.clear();
    _touched.clear();
    _notify();
  }

  /// Replace the initial snapshot (e.g. after loading a record from the
  /// server) and optionally clear current values so the form becomes clean.
  void setInitialValues(
    Map<String, dynamic> values, {
    bool resetValues = false,
  }) {
    _initialValues
      ..clear()
      ..addAll(values);
    if (resetValues) {
      _values
        ..clear()
        ..addAll(values);
      _errors.clear();
      _touched.clear();
      _validating.clear();
      for (final name in _asyncTokens.keys) {
        _asyncTokens[name] = ++_tokenSeed;
      }
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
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
