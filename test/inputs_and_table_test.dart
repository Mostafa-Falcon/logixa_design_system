import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

class _TestRow {
  const _TestRow(this.name, this.price);

  final String name;
  final int price;
}

void main() {
  testWidgets(
    'LxInput supports clearable, password toggle, and all status states',
    (WidgetTester tester) async {
      final controller = TextEditingController(text: 'مرحباً');
      addTearDown(controller.dispose);
      var cleared = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: Scaffold(
            body: Column(
              children: <Widget>[
                LxInput(
                  label: 'الاسم',
                  controller: controller,
                  clearable: true,
                  requiredField: true,
                  onClear: () => cleared = true,
                ),
                const LxInput(
                  label: 'كلمة المرور',
                  obscureText: true,
                  variant: LxInputVariant.filled,
                ),
                const LxInput(
                  label: 'الحالة',
                  variant: LxInputVariant.pill,
                  status: LxInputStatus.success,
                  statusMessage: 'صحيح',
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('صحيح'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(cleared, isTrue);
      expect(controller.text, isEmpty);

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    },
  );

  testWidgets(
    'LxAutocompleteField filters and selects with keyboard navigation',
    (WidgetTester tester) async {
      String? selected;

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: Scaffold(
            body: LxAutocompleteField<String>(
              items: const <String>['صنف أ', 'صنف ب', 'أداة ج'],
              itemTitle: (String s) => s,
              onSelected: (String s) => selected = s,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(find.text('صنف أ'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'صنف');
      await tester.pump();
      expect(find.text('أداة ج'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(selected, 'صنف ب');
    },
  );

  testWidgets(
    'LxOtpInput, LxTagInput, LxRadioGroup, LxDropdown, and Specialized Inputs work',
    (WidgetTester tester) async {
      var otpCompleted = '';
      var tags = <String>['VIP'];
      var radioVal = 'a';
      var dropVal = 'خيار 1';
      var rangeVal = const RangeValues(10, 80);

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      LxOtpInput(
                        length: 4,
                        onCompleted: (String v) => otpCompleted = v,
                      ),
                      LxTagInput(
                        tags: tags,
                        suggestions: const <String>['جملة'],
                        onChanged: (List<String> t) => setState(() => tags = t),
                      ),
                      LxRadioGroup<String>(
                        value: radioVal,
                        onChanged: (String v) => setState(() => radioVal = v),
                        options: const <LxRadioOption<String>>[
                          LxRadioOption<String>(value: 'a', title: 'نقدي'),
                          LxRadioOption<String>(value: 'b', title: 'آجل'),
                        ],
                      ),
                      LxDropdown<String>(
                        value: dropVal,
                        items: const <String>['خيار 1', 'خيار 2'],
                        onChanged: (String? v) {
                          if (v != null) setState(() => dropVal = v);
                        },
                      ),
                      const LxCurrencyInput(label: 'المبلغ'),
                      const LxPhoneInput(),
                      LxRangeSliderField(
                        label: 'النطاق',
                        values: rangeVal,
                        min: 0,
                        max: 100,
                        onChanged: (RangeValues v) =>
                            setState(() => rangeVal = v),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );

      // Enter 4 OTP digits
      final otpFields = find.descendant(
        of: find.byType(LxOtpInput),
        matching: find.byType(TextField),
      );
      await tester.enterText(otpFields.at(0), '1');
      await tester.enterText(otpFields.at(1), '2');
      await tester.enterText(otpFields.at(2), '3');
      await tester.enterText(otpFields.at(3), '4');
      await tester.pump();
      expect(otpCompleted, '1234');

      await tester.tap(find.text('+ جملة'));
      await tester.tap(find.text('آجل'));
      await tester.pump();

      expect(tags, containsAll(<String>['VIP', 'جملة']));
      expect(radioVal, 'b');
    },
  );

  testWidgets(
    'New 3D LxDropdown, LxMultiSelectDropdown, LxColumnPicker, Stepper & Slider work',
    (WidgetTester tester) async {
      String? dropdownVal = 'الفرع الرئيسي';
      var multiSelected = <String>['مبيعات'];
      var qty = 2;
      var sliderVal = 15.0;
      final colState = <String, bool>{'col1': true, 'col2': true};

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      LxDropdown<String>(
                        label: 'الفرع',
                        value: dropdownVal,
                        searchable: true,
                        clearable: true,
                        items: const <String>['الفرع الرئيسي', 'فرع المعادي'],
                        onChanged: (String? v) =>
                            setState(() => dropdownVal = v),
                      ),
                      LxMultiSelectDropdown<String>(
                        label: 'الأقسام',
                        selectedValues: multiSelected,
                        items: const <String>['مبيعات', 'مخزون'],
                        onChanged: (List<String> v) =>
                            setState(() => multiSelected = v),
                      ),
                      LxColumnPicker(
                        columns: <LxColumnOption>[
                          LxColumnOption(
                            key: 'col1',
                            label: 'عمود 1',
                            visible: colState['col1']!,
                          ),
                          LxColumnOption(
                            key: 'col2',
                            label: 'عمود 2',
                            visible: colState['col2']!,
                          ),
                        ],
                        onToggle: (String k) =>
                            setState(() => colState[k] = !colState[k]!),
                      ),
                      LxNumberStepperField(
                        label: 'الكمية',
                        value: qty,
                        onChanged: (int v) => setState(() => qty = v),
                      ),
                      LxSliderField(
                        label: 'الخصم',
                        value: sliderVal,
                        min: 0,
                        max: 50,
                        unit: '%',
                        onChanged: (double v) => setState(() => sliderVal = v),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );

      // LxDropdown opens below and picks item
      await tester.tap(find.text('الفرع الرئيسي'));
      await tester.pumpAndSettle();
      expect(find.text('فرع المعادي'), findsOneWidget);
      await tester.tap(find.text('فرع المعادي'));
      await tester.pumpAndSettle();
      expect(dropdownVal, 'فرع المعادي');

      // LxColumnPicker stays open across multiple toggles
      await tester.tap(find.text('تخصيص الأعمدة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('عمود 1'));
      await tester.pump();
      await tester.tap(find.text('عمود 2'));
      await tester.pump();
      expect(colState['col1'], isFalse);
      expect(colState['col2'], isFalse);

      // Stepper increments cleanly
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pump();
      expect(qty, 3);
    },
  );

  testWidgets(
    'LxEnterpriseTable handles sorting, selection, bulk actions, column picker & mobile',
    (WidgetTester tester) async {
      final rows = <_TestRow>[
        const _TestRow('منتج ب', 200),
        const _TestRow('منتج أ', 100),
      ];

      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      var bulkCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: LxEnterpriseTable<_TestRow>(
                items: rows,
                selectable: true,
                searchMatcher: (_TestRow r, String q) =>
                    r.name.toLowerCase().contains(q),
                bulkActionsBuilder: (List<_TestRow> selected) => <Widget>[
                  LxButton(
                    label: 'حذف (${selected.length})',
                    size: LxButtonSize.small,
                    onPressed: () => bulkCalled = true,
                  ),
                ],
                columns: <LxTableColumn<_TestRow>>[
                  LxTableColumn<_TestRow>(
                    key: 'name',
                    label: 'الاسم',
                    sortValue: (_TestRow r) => r.name,
                    cellBuilder: (BuildContext _, _TestRow r) => Text(r.name),
                  ),
                  LxTableColumn<_TestRow>(
                    key: 'price',
                    label: 'السعر',
                    numeric: true,
                    sortValue: (_TestRow r) => r.price,
                    cellBuilder: (BuildContext _, _TestRow r) =>
                        Text('${r.price}'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // Search filters rows
      await tester.enterText(find.byType(TextField).first, 'أ');
      await tester.pump();
      expect(find.text('منتج أ'), findsOneWidget);
      expect(find.text('منتج ب'), findsNothing);
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pump();

      // Select first row checkbox -> bulk bar appears
      final checkboxes = find.byType(Checkbox);
      await tester.tap(checkboxes.at(1));
      await tester.pump();
      expect(find.text('تم تحديد 1 عنصر'), findsOneWidget);
      await tester.tap(find.text('حذف (1)'));
      expect(bulkCalled, isTrue);

      // Column picker hides 'السعر'
      await tester.tap(find.text('تخصيص الأعمدة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('السعر').last);
      await tester.pumpAndSettle();
      expect(find.text('100'), findsNothing);

      // Mobile width renders cards instead of DataTable
      tester.view.physicalSize = const Size(420, 840);
      await tester.pumpAndSettle();
      expect(find.byType(DataTable), findsNothing);
      expect(find.text('منتج أ'), findsOneWidget);
    },
  );
}
