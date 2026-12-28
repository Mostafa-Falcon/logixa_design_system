import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  testWidgets(
    'LxThemeController switches dark, 3D, depth, style, radius and RTL/LTR',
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
                home: Builder(
                  builder: (BuildContext innerContext) {
                    final tokens = LxTokens.of(innerContext);
                    return Directionality(
                      textDirection: tokens.textDirection,
                      child: Scaffold(
                        body: Column(
                          children: <Widget>[
                            const LxCard(
                              tiltOnHover: true,
                              child: Text('بطاقة'),
                            ),
                            Text('dir:${tokens.textDirection.name}'),
                            Text('style:${tokens.surfaceStyle.name}'),
                            Text('depth:${tokens.depth3D}'),
                            Text('md:${tokens.spacing.md}'),
                            const LxGap.md(),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('dir:rtl'), findsOneWidget);
      expect(find.text('style:elevated3D'), findsOneWidget);
      expect(find.text('md:16.0'), findsOneWidget);
      expect(
        LxTokens.of(tester.element(find.text('بطاقة'))).palette.isDark,
        isFalse,
      );

      controller
        ..toggleDark()
        ..toggleDirection()
        ..setDensity(LxDensity.compact)
        ..setSurfaceStyle(LxSurfaceStyle.glass)
        ..setDepth3D(5)
        ..setRadius(100)
        ..setFontFamily('Roboto');
      await tester.pumpAndSettle();

      expect(
        LxTokens.of(tester.element(find.text('بطاقة'))).palette.isDark,
        isTrue,
      );
      expect(find.text('dir:ltr'), findsOneWidget);
      expect(find.text('style:glass'), findsOneWidget);
      expect(find.text('depth:1.5'), findsOneWidget);
      expect(find.text('md:12.0'), findsOneWidget);
      expect(controller.radius, 28.0);
      expect(controller.fontFamily, 'Roboto');

      const customLight = LxPalette.standard();
      controller
        ..setDark(false)
        ..lightPalette = customLight.copyWith(primary: const Color(0xFF7C3AED));
      await tester.pumpAndSettle();
      expect(
        LxTokens.of(tester.element(find.text('بطاقة'))).palette.primary,
        const Color(0xFF7C3AED),
      );
    },
  );

  testWidgets('LxResponsive, LxAdaptiveGrid and LxSplitView adapt by width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: LxTheme.build(LxTokens.fallback.copyWith(useGoogleFonts: false)),
        home: const Scaffold(
          body: Column(
            children: <Widget>[
              LxAdaptiveGrid(
                minItemWidth: 300,
                maxColumns: 3,
                children: <Widget>[
                  Text('عنصر 1'),
                  Text('عنصر 2'),
                  Text('عنصر 3'),
                ],
              ),
              LxSplitView(master: Text('القائمة'), detail: Text('التفاصيل')),
            ],
          ),
        ),
      ),
    );

    expect(find.text('القائمة'), findsOneWidget);
    expect(find.text('التفاصيل'), findsOneWidget);

    tester.view.physicalSize = const Size(420, 840);
    await tester.pumpWidget(
      MaterialApp(
        theme: LxTheme.build(LxTokens.fallback.copyWith(useGoogleFonts: false)),
        home: const Scaffold(
          body: LxSplitView(master: Text('القائمة'), detail: Text('التفاصيل')),
        ),
      ),
    );
    expect(find.text('القائمة'), findsOneWidget);
    expect(find.text('التفاصيل'), findsNothing);
  });

  testWidgets(
    'Modals, Toast, AlertBanner, CopyBadge, LoadingOverlay and ExpansionCard',
    (WidgetTester tester) async {
      bool? dialogResult;
      var dismissed = false;

      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: LxLoadingOverlay(
                  loading: false,
                  label: 'جاري الحفظ',
                  child: SingleChildScrollView(
                    child: Column(
                      children: <Widget>[
                        LxAlertBanner(
                          title: 'تحذير',
                          message: 'تحقق من البيانات',
                          tone: LxAlertTone.warning,
                          onDismiss: () => dismissed = true,
                        ),
                        const LxCopyBadge(value: 'INV-2026'),
                        const LxExpansionCard(
                          title: 'تفاصيل الفاتورة',
                          child: Text('محتوى مخفي'),
                        ),
                        LxButton(
                          label: 'تأكيد',
                          onPressed: () async {
                            dialogResult = await showLxConfirmDialog(
                              context: context,
                              title: 'حذف السجل',
                              message: 'هل أنت متأكد؟',
                              confirmLabel: 'نعم',
                              cancelLabel: 'إلغاء',
                              danger: true,
                            );
                          },
                        ),
                        LxButton(
                          label: 'نافذة متجاوبة',
                          onPressed: () => showLxAdaptiveSheet<void>(
                            context: context,
                            title: 'نموذج سريع',
                            builder: (_) => const Text('داخل النافذة'),
                          ),
                        ),
                        LxButton(
                          label: 'تنبيه عائم',
                          onPressed: () => showLxToast(
                            context: context,
                            message: 'تم الحفظ بنجاح',
                            tone: LxToastTone.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.close_rounded));
      expect(dismissed, isTrue);

      await tester.tap(find.text('تفاصيل الفاتورة'));
      await tester.pumpAndSettle();
      expect(find.text('محتوى مخفي'), findsOneWidget);

      await tester.tap(find.text('تأكيد'));
      await tester.pumpAndSettle();
      expect(find.text('حذف السجل'), findsOneWidget);
      await tester.tap(find.text('نعم'));
      await tester.pumpAndSettle();
      expect(dialogResult, isTrue);

      // Desktop opens Dialog for showLxAdaptiveSheet
      await tester.tap(find.text('نافذة متجاوبة'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('داخل النافذة'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded).last);
      await tester.pumpAndSettle();

      // Mobile opens ModalBottomSheet
      tester.view.physicalSize = const Size(420, 840);
      await tester.pumpAndSettle();
      await tester.tap(find.text('نافذة متجاوبة'));
      await tester.pumpAndSettle();
      expect(find.text('داخل النافذة'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded).last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('تنبيه عائم'));
      await tester.pump();
      expect(find.text('تم الحفظ بنجاح'), findsOneWidget);
    },
  );
}
