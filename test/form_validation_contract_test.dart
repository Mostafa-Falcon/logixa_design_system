import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  group('LxFormValidators', () {
    test('email accepts long TLDs and rejects malformed addresses', () {
      final email = LxFormValidators.email();
      expect(email('user@company.technology'), isNull);
      expect(email('user@sub.domain.co'), isNull);
      expect(email(' user@domain.com '), isNull);
      expect(email('a..b@domain.com'), isNotNull);
      expect(email('user@-domain.com'), isNotNull);
      expect(email('user@domain'), isNotNull);
      expect(email('user@domain.c'), isNotNull);
      expect(email(''), isNull);
      expect(email(null), isNull);
    });

    test('integer, decimal, positive and negative validators', () {
      final integer = LxFormValidators.integer();
      expect(integer('42'), isNull);
      expect(integer('-7'), isNull);
      expect(integer('4.2'), isNotNull);
      expect(integer('abc'), isNotNull);
      expect(integer(''), isNull);

      final decimal = LxFormValidators.decimal(maxDecimals: 2);
      expect(decimal('12.5'), isNull);
      expect(decimal('12.50'), isNull);
      expect(decimal('12.505'), isNotNull);
      expect(decimal('1,200.5'), isNull);
      expect(decimal('abc'), isNotNull);

      final positive = LxFormValidators.positive();
      expect(positive('0.01'), isNull);
      expect(positive('0'), isNotNull);
      expect(positive('-3'), isNotNull);

      final negative = LxFormValidators.negative();
      expect(negative('-3'), isNull);
      expect(negative('0'), isNotNull);
      expect(negative('3'), isNotNull);
    });

    test('range enforces inclusive bounds', () {
      final range = LxFormValidators.range(min: 1, max: 10);
      expect(range('1'), isNull);
      expect(range('10'), isNull);
      expect(range('0'), isNotNull);
      expect(range('11'), isNotNull);
      expect(range('x'), isNotNull);
    });

    test('currency accepts symbols, separators and enforces precision', () {
      final currency = LxFormValidators.currency();
      expect(currency('1,250.50'), isNull);
      expect(currency(r'$1,250.50'), isNull);
      expect(currency('1,250.50 ر.س'), isNull);
      expect(currency('EGP 99'), isNull);
      expect(currency('-10'), isNotNull);
      expect(currency('10.999'), isNotNull);
      expect(currency('abc'), isNotNull);

      final signed = LxFormValidators.currency(allowNegative: true);
      expect(signed('-10.5'), isNull);
    });
  });

  group('LxFormController dirty tracking', () {
    test('deep compares lists and maps so reverting clears dirty', () {
      final form = LxFormController(
        initialValues: <String, dynamic>{
          'tags': <String>['a', 'b'],
          'meta': <String, dynamic>{'k': 1},
        },
      );
      addTearDown(form.dispose);
      expect(form.isDirty, isFalse);

      form.setValue('tags', <String>['a', 'c']);
      expect(form.isDirty, isTrue);

      form.setValue('tags', <String>['a', 'b']);
      expect(form.isDirty, isFalse);

      form.setValue('meta', <String, dynamic>{'k': 2});
      expect(form.isDirty, isTrue);
      form.setValue('meta', <String, dynamic>{'k': 1});
      expect(form.isDirty, isFalse);
    });

    test('re-registering a field keeps its current value', () {
      final form = LxFormController(initialValues: <String, dynamic>{'a': 1});
      addTearDown(form.dispose);
      form
        ..setValue('a', 2)
        ..registerField<int>('a', initialValue: 99);
      expect(form.getValue<int>('a'), 2);
      expect(form.isDirty, isTrue);
    });

    test('reset clears errors and restores the initial snapshot', () {
      final form = LxFormController(initialValues: <String, dynamic>{'a': 'x'});
      addTearDown(form.dispose);
      form
        ..registerField<String>('a', validator: LxFormValidators.required())
        ..setValue('a', '');
      expect(form.validate(), isFalse);
      expect(form.getError('a'), isNotNull);

      form.reset();
      expect(form.getError('a'), isNull);
      expect(form.isTouched('a'), isFalse);
      expect(form.getValue<String>('a'), 'x');
      expect(form.isDirty, isFalse);
    });

    test('setInitialValues refreshes the clean baseline', () {
      final form = LxFormController(initialValues: <String, dynamic>{'a': 1});
      addTearDown(form.dispose);
      form.setValue('a', 5);
      expect(form.isDirty, isTrue);
      form.setInitialValues(<String, dynamic>{'a': 5});
      expect(form.isDirty, isFalse);
    });
  });

  group('LxFormController async validation', () {
    test('validates asynchronously and reports isValidating', () async {
      final completer = Completer<String?>();
      final form = LxFormController();
      addTearDown(form.dispose);
      form
        ..registerField<String>(
          'username',
          asyncValidator: (_) => completer.future,
        )
        ..setValue('username', 'taken');

      expect(form.isValidating, isTrue);
      expect(form.isFieldValidating('username'), isTrue);

      completer.complete('الاسم مستخدم');
      await Future<void>.delayed(Duration.zero);

      expect(form.isValidating, isFalse);
      expect(form.getError('username'), 'الاسم مستخدم');
    });

    test('discards a stale async result when the value changes', () async {
      final first = Completer<String?>();
      final second = Completer<String?>();
      var calls = 0;
      final form = LxFormController();
      addTearDown(form.dispose);
      form
        ..registerField<String>(
          'username',
          asyncValidator: (_) => ++calls == 1 ? first.future : second.future,
        )
        ..setValue('username', 'taken')
        ..setValue('username', 'free');

      // The older request resolves with an error after the newer value.
      first.complete('الاسم مستخدم');
      await Future<void>.delayed(Duration.zero);
      expect(form.getError('username'), isNull);
      expect(form.isFieldValidating('username'), isTrue);

      second.complete(null);
      await Future<void>.delayed(Duration.zero);
      expect(form.getError('username'), isNull);
      expect(form.isFieldValidating('username'), isFalse);
    });

    test('validateAsync awaits all async validators', () async {
      final form = LxFormController();
      addTearDown(form.dispose);
      form
        ..registerField<String>(
          'code',
          asyncValidator: (String? v) async => v == 'X' ? 'كود محجوز' : null,
        )
        ..setValue('code', 'X');
      expect(await form.validateAsync(), isFalse);
      expect(form.getError('code'), 'كود محجوز');

      form.setValue('code', 'Y');
      expect(await form.validateAsync(), isTrue);
      expect(form.getError('code'), isNull);
    });

    test('reset cancels an in-flight async validation', () async {
      final completer = Completer<String?>();
      final form = LxFormController(
        initialValues: <String, dynamic>{'code': 'A'},
      );
      addTearDown(form.dispose);
      form
        ..registerField<String>('code', asyncValidator: (_) => completer.future)
        ..setValue('code', 'B')
        ..reset();
      completer.complete('error');
      await Future<void>.delayed(Duration.zero);
      expect(form.getError('code'), isNull);
      expect(form.isValidating, isFalse);
    });

    test('a throwing async validator surfaces a friendly error', () async {
      final form = LxFormController();
      addTearDown(form.dispose);
      form
        ..registerField<String>(
          'code',
          asyncValidator: (_) => Future<String?>.error(StateError('network')),
        )
        ..setValue('code', 'A');
      await Future<void>.delayed(Duration.zero);
      expect(form.getError('code'), isNotNull);
      expect(form.isValidating, isFalse);
    });
  });
}
