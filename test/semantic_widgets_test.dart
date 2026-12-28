import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  testWidgets('status chip uses semantic container roles', (
    WidgetTester tester,
  ) async {
    final tokens = LxTokens.fallback.copyWith(useGoogleFonts: false);

    await tester.pumpWidget(
      MaterialApp(
        theme: LxTheme.build(tokens),
        home: const Scaffold(
          body: LxStatusChip(label: 'مكتمل', tone: LxStatusTone.success),
        ),
      ),
    );

    final container = tester.widget<Container>(
      find
          .ancestor(of: find.text('مكتمل'), matching: find.byType(Container))
          .first,
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.color, tokens.semanticColors.successContainer);
  });

  testWidgets('dropdown control height follows density tokens', (
    WidgetTester tester,
  ) async {
    const tokens = LxTokens(
      palette: LxPalette.standard(),
      density: LxDensity.compact,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: LxTheme.build(tokens),
        home: Scaffold(
          body: LxDropdown<String>(
            value: 'one',
            items: const <String>['one', 'two'],
            onChanged: (_) {},
          ),
        ),
      ),
    );

    final dropdownTrigger = find.byType(AnimatedContainer).first;
    expect(
      tester.getSize(dropdownTrigger).height,
      tokens.foundation.controls.medium,
    );
  });
}
