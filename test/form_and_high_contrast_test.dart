import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  group('High-Contrast & Accessibility Presets', () {
    test('LxPalette.highContrastLight provides WCAG AAA contrast colors', () {
      const palette = LxPalette.highContrastLight();
      expect(palette.brightness, Brightness.light);
      expect(palette.background, Colors.white);
      expect(palette.border, Colors.black);
      expect(palette.textPrimary, Colors.black);
      expect(palette.isDark, isFalse);
    });

    test('LxPalette.highContrastDark provides dark high contrast tokens', () {
      const palette = LxPalette.highContrastDark();
      expect(palette.brightness, Brightness.dark);
      expect(palette.background, Colors.black);
      expect(palette.border, Colors.white);
      expect(palette.textPrimary, Colors.white);
      expect(palette.isDark, isTrue);
    });

    test('LxThemeController toggles high-contrast mode', () {
      final controller = LxThemeController();
      expect(controller.highContrast, isFalse);

      controller.setHighContrast(true);
      expect(controller.highContrast, isTrue);
      expect(controller.lightPalette.background, Colors.white);

      controller.toggleHighContrast();
      expect(controller.highContrast, isFalse);
    });
  });

  group('LxFormScope & LxFormController Validation', () {
    test('LxFormValidators required and email validations work', () {
      final req = LxFormValidators.required();
      expect(req(null), isNotNull);
      expect(req('   '), isNotNull);
      expect(req('test'), isNull);

      final email = LxFormValidators.email();
      expect(email('invalid-email'), isNotNull);
      expect(email('user@domain.com'), isNull);
    });

    test('LxFormValidators numeric and phone validations work', () {
      final numVal = LxFormValidators.numeric();
      expect(numVal('abc'), isNotNull);
      expect(numVal('123.45'), isNull);

      final phoneVal = LxFormValidators.phone();
      expect(phoneVal('abc'), isNotNull);
      expect(phoneVal('+201234567890'), isNull);
    });

    test(
      'LxFormController tracks values, errors, dirty state, and validation',
      () {
        final form = LxFormController(initialValues: {'name': 'Logixa'});
        expect(form.getValue<String>('name'), 'Logixa');
        expect(form.isDirty, isFalse);
        expect(form.isValid, isTrue);

        form
          ..registerField(
            'name',
            initialValue: 'Logixa',
            validator: LxFormValidators.required(),
          )
          ..registerField('email', validator: LxFormValidators.email())
          ..setValue('email', 'bad-email');
        expect(form.isDirty, isTrue);

        final isValid = form.validate();
        expect(isValid, isFalse);
        expect(form.getError('email'), isNotNull);

        form.setValue('email', 'admin@logixa.app');
        expect(form.validate(), isTrue);
        expect(form.getError('email'), isNull);

        form.reset();
        expect(form.isDirty, isFalse);
        expect(form.getValue<String>('name'), 'Logixa');
      },
    );

    testWidgets('LxFormScope provides controller context in widget tree', (
      WidgetTester tester,
    ) async {
      final formController = LxFormController()
        ..registerField(
          'username',
          validator: LxFormValidators.required('Username is required'),
        );

      late LxFormController scopeController;

      await tester.pumpWidget(
        MaterialApp(
          home: LxFormScope(
            notifier: formController,
            child: Builder(
              builder: (context) {
                scopeController = LxFormScope.of(context)!;
                return Text(scopeController.getError('username') ?? 'No error');
              },
            ),
          ),
        ),
      );

      expect(find.text('No error'), findsOneWidget);

      scopeController.validate();
      await tester.pump();

      expect(find.text('Username is required'), findsOneWidget);
    });
  });
}
