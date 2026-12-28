import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  setUpAll(() {
    // Prevent network HTTP calls during offline widget tests while still
    // exercising GoogleFonts resolution code paths.
    LxFonts.configure(allowRuntimeFetching: false);
  });

  testWidgets(
    'LxText renders all variants, tones, selectable, rich and gradient',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: const Scaffold(
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  LxText.display('عرض رئيسي'),
                  LxText.heading('عنوان رئيسي'),
                  LxText.subheading('عنوان فرعي'),
                  LxText.body('نص عادي'),
                  LxText.caption('توضيح'),
                  LxText.label('تسمية'),
                  LxText.button('نص زر'),
                  LxText.number('12,500'),
                  LxText.onDark('على خلفية داكنة'),
                  LxText(
                    'خطأ واضح',
                    tone: LxTextTone.danger,
                    decoration: TextDecoration.underline,
                  ),
                  LxText('قابل للنسخ', selectable: true),
                  LxText(
                    'تدرج لوني',
                    gradient: LinearGradient(
                      colors: <Color>[Colors.blue, Colors.cyan],
                    ),
                  ),
                  LxText.rich(
                    TextSpan(
                      text: 'الجزء الأول ',
                      children: <InlineSpan>[TextSpan(text: 'الجزء الثاني')],
                    ),
                  ),
                  LxText.rich(
                    TextSpan(text: 'نص غني قابل للتحديد'),
                    selectable: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('عرض رئيسي'), findsOneWidget);
      expect(find.text('عنوان رئيسي'), findsOneWidget);
      expect(find.text('12,500'), findsOneWidget);
      expect(find.byType(SelectableText), findsNWidgets(2));
      expect(find.byType(ShaderMask), findsOneWidget);
      expect(find.textContaining('الجزء الثاني'), findsOneWidget);

      final errText = tester.widget<Text>(find.text('خطأ واضح'));
      expect(errText.style?.color, const LxPalette.standard().danger);
      expect(errText.style?.decoration, TextDecoration.underline);
    },
  );

  testWidgets(
    'LxThemeController switches font presets without runtime fetching',
    (WidgetTester tester) async {
      final controller = LxThemeController()..setUseGoogleFonts(false);
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        LxThemeScope(
          controller: controller,
          child: AnimatedBuilder(
            animation: controller,
            builder: (BuildContext context, Widget? _) {
              return MaterialApp(
                theme: controller.themeData,
                home: const Scaffold(
                  body: LxText('نص متغير الخط', variant: LxTextVariant.heading),
                ),
              );
            },
          ),
        ),
      );

      final initialText = tester.widget<Text>(find.text('نص متغير الخط'));
      expect(initialText.style?.fontFamily, contains('Cairo'));

      controller.setFontPreset(LxFontPreset.tajawal);
      await tester.pumpAndSettle();

      final tajawalText = tester.widget<Text>(find.text('نص متغير الخط'));
      expect(tajawalText.style?.fontFamily, contains('Tajawal'));

      // Custom non-Google font falls back cleanly without throwing
      controller.setFontFamily('MyLocalCustomFont');
      await tester.pumpAndSettle();

      final customText = tester.widget<Text>(find.text('نص متغير الخط'));
      expect(customText.style?.fontFamily, 'MyLocalCustomFont');

      // Disabling GoogleFonts uses raw fontFamily directly
      controller.setUseGoogleFonts(false);
      await tester.pumpAndSettle();
      expect(controller.tokens.useGoogleFonts, isFalse);
    },
  );
}
