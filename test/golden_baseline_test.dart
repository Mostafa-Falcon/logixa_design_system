import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

import 'support/lx_golden_fonts.dart';

/// Golden image baselines for the package's foundational widgets.
///
/// The matrix covers the two visual axes that most often regress in a
/// RTL-first design system: text direction (RTL/LTR) and palette (light/dark).
/// Update baselines intentionally with:
///
///     flutter test test/golden_baseline_test.dart --update-goldens
///
/// Goldens are rendered at a fixed physical size and device-pixel ratio so
/// results are reproducible across machines running the same Flutter version.
void main() {
  // Register the real font faces before the first frame is rasterized so the
  // golden baselines capture legible text instead of placeholder boxes.
  setUpAll(LxGoldenFonts.load);

  // Font rasterization differs by a fraction of a percent between operating
  // systems (Linux CI runners vs. Windows/macOS developer machines). Swap in
  // a tolerant comparator for each golden test and restore the framework's
  // default afterwards; real layout/color regressions still fail.
  late GoldenFileComparator originalComparator;
  setUp(() {
    originalComparator = goldenFileComparator;
    goldenFileComparator = _TolerantGoldenComparator(
      Uri.parse('test/golden_baseline_test.dart'),
    );
  });
  tearDown(() {
    goldenFileComparator = originalComparator;
  });

  const surfaceSize = Size(720, 480);
  const pixelRatio = 1.0;

  /// Builds a deterministic host around the widget under test.
  ///
  /// Google Fonts are disabled so glyph rendering never depends on network
  /// availability or on a platform font that differs between machines.
  Widget host({
    required Widget child,
    required bool isDark,
    required TextDirection direction,
  }) {
    // The theme defaults to the 'Cairo' family, which is not installed in the
    // headless test environment and would render every glyph as a tofu box.
    // Pinning the family to the platform's bundled default keeps the pixel
    // output deterministic across machines.
    // Roboto covers Latin only and Noto Sans Arabic covers Arabic only. The
    // primary family is picked per direction and the other one is registered
    // as a fallback so mixed Arabic/Latin content renders completely instead
    // of dropping the Latin runs. Both are bundled under `test/fonts`.
    final controller = LxThemeController(
      isDark: isDark,
      textDirection: direction,
      enable3D: false,
      useGoogleFonts: false,
      fontFamily: direction == TextDirection.rtl
          ? LxGoldenFonts.arabicFamily
          : LxGoldenFonts.robotoFamily,
    )..setDensity(LxDensity.comfortable);

    addTearDown(controller.dispose);

    return LxThemeScope(
      controller: controller,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: controller.themeData.copyWith(
          textTheme: controller.themeData.textTheme.apply(
            fontFamilyFallback: direction == TextDirection.rtl
                ? const <String>[LxGoldenFonts.robotoFamily]
                : const <String>[LxGoldenFonts.arabicFamily],
          ),
        ),
        home: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: Center(
              child: Padding(padding: const EdgeInsets.all(24), child: child),
            ),
          ),
        ),
      ),
    );
  }

  /// Pumps [child] inside the deterministic [host] and asserts its golden.
  Future<void> expectGolden(
    WidgetTester tester, {
    required Widget child,
    required String name,
    required bool isDark,
    required TextDirection direction,
  }) async {
    tester.view.physicalSize = surfaceSize * pixelRatio;
    tester.view.devicePixelRatio = pixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      host(child: child, isDark: isDark, direction: direction),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  /// Shared button row so every case exercises the same control surface.
  Widget buttonRow() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: <Widget>[
        LxButton(label: 'تأكيد', onPressed: () {}),
        LxButton(
          label: 'Cancel',
          variant: LxButtonVariant.outline,
          onPressed: () {},
        ),
        const LxButton(label: 'Disabled', variant: LxButtonVariant.tonal),
      ],
    );
  }

  group('Golden baselines: direction x palette', () {
    testWidgets('LxCard — RTL light', (WidgetTester tester) async {
      await expectGolden(
        tester,
        name: 'lx_card_rtl_light',
        isDark: false,
        direction: TextDirection.rtl,
        child: LxCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const LxText.heading('بطاقة تجريبية'),
              const SizedBox(height: 12),
              buttonRow(),
            ],
          ),
        ),
      );
    });

    testWidgets('LxCard — LTR dark', (WidgetTester tester) async {
      await expectGolden(
        tester,
        name: 'lx_card_ltr_dark',
        isDark: true,
        direction: TextDirection.ltr,
        child: LxCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const LxText.heading('Sample card'),
              const SizedBox(height: 12),
              buttonRow(),
            ],
          ),
        ),
      );
    });

    testWidgets('LxBadge — RTL light', (WidgetTester tester) async {
      await expectGolden(
        tester,
        name: 'lx_badge_rtl_light',
        isDark: false,
        direction: TextDirection.rtl,
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            LxBadge(count: 5, child: Icon(Icons.mail_outline_rounded)),
            SizedBox(width: 16),
            LxBadge(count: 120, child: Icon(Icons.notifications_none_rounded)),
            SizedBox(width: 16),
            LxBadge(showDot: true, child: Icon(Icons.favorite_border_rounded)),
          ],
        ),
      );
    });

    testWidgets('LxBadge — LTR dark', (WidgetTester tester) async {
      await expectGolden(
        tester,
        name: 'lx_badge_ltr_dark',
        isDark: true,
        direction: TextDirection.ltr,
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            LxBadge(count: 5, child: Icon(Icons.mail_outline_rounded)),
            SizedBox(width: 16),
            LxBadge(count: 120, child: Icon(Icons.notifications_none_rounded)),
            SizedBox(width: 16),
            LxBadge(showDot: true, child: Icon(Icons.favorite_border_rounded)),
          ],
        ),
      );
    });

    testWidgets('LxStatCard — RTL light', (WidgetTester tester) async {
      await expectGolden(
        tester,
        name: 'lx_stat_card_rtl_light',
        isDark: false,
        direction: TextDirection.rtl,
        child: const LxStatCard(
          title: 'الإيرادات',
          value: '12,400',
          icon: Icons.trending_up_rounded,
          trend: '+12%',
        ),
      );
    });

    testWidgets('LxStatCard — LTR dark', (WidgetTester tester) async {
      await expectGolden(
        tester,
        name: 'lx_stat_card_ltr_dark',
        isDark: true,
        direction: TextDirection.ltr,
        child: const LxStatCard(
          title: 'Revenue',
          value: '12,400',
          icon: Icons.trending_down_rounded,
          trend: '-4%',
          trendPositive: false,
        ),
      );
    });

    testWidgets('LxPageHeader — RTL light', (WidgetTester tester) async {
      await expectGolden(
        tester,
        name: 'lx_page_header_rtl_light',
        isDark: false,
        direction: TextDirection.rtl,
        child: const LxPageHeader(
          title: 'الطلبات',
          subtitle: 'آخر تحديث قبل دقيقة',
          badge: '24',
        ),
      );
    });

    testWidgets('LxPageHeader — LTR dark', (WidgetTester tester) async {
      await expectGolden(
        tester,
        name: 'lx_page_header_ltr_dark',
        isDark: true,
        direction: TextDirection.ltr,
        child: const LxPageHeader(
          title: 'Orders',
          subtitle: 'Updated a minute ago',
          badge: '24',
        ),
      );
    });
  });

  group('Golden baselines: form and status surfaces', () {
    testWidgets('LxInput and LxStatusChip — RTL light', (
      WidgetTester tester,
    ) async {
      await expectGolden(
        tester,
        name: 'lx_input_rtl_light',
        isDark: false,
        direction: TextDirection.rtl,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LxInput(
              label: 'البريد الإلكتروني',
              hint: 'name@example.com',
              helperText: 'سنرسل رسالة تأكيد',
            ),
            SizedBox(height: 16),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                LxStatusChip(
                  label: 'مدفوع',
                  tone: LxStatusTone.success,
                  showDot: true,
                ),
                SizedBox(width: 8),
                LxStatusChip(label: 'قيد المراجعة', tone: LxStatusTone.warning),
                SizedBox(width: 8),
                LxStatusChip(label: 'ملغى', tone: LxStatusTone.danger),
              ],
            ),
          ],
        ),
      );
    });

    testWidgets('LxInput and LxStatusChip — LTR dark', (
      WidgetTester tester,
    ) async {
      await expectGolden(
        tester,
        name: 'lx_input_ltr_dark',
        isDark: true,
        direction: TextDirection.ltr,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LxInput(
              label: 'Email address',
              hint: 'name@example.com',
              helperText: 'We will send a confirmation message',
            ),
            SizedBox(height: 16),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                LxStatusChip(
                  label: 'Paid',
                  tone: LxStatusTone.success,
                  showDot: true,
                ),
                SizedBox(width: 8),
                LxStatusChip(label: 'Pending', tone: LxStatusTone.warning),
                SizedBox(width: 8),
                LxStatusChip(label: 'Cancelled', tone: LxStatusTone.danger),
              ],
            ),
          ],
        ),
      );
    });

    testWidgets('LxProgressBar and LxEmptyState — RTL light', (
      WidgetTester tester,
    ) async {
      await expectGolden(
        tester,
        name: 'lx_progress_empty_rtl_light',
        isDark: false,
        direction: TextDirection.rtl,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const LxProgressBar(
              value: 0.68,
              label: 'تقدم المشروع',
              trailingText: '68%',
            ),
            const SizedBox(height: 20),
            LxEmptyState(
              title: 'لا توجد طلبات',
              subtitle: 'ستظهر الطلبات الجديدة هنا',
              action: LxButton(label: 'إضافة طلب', onPressed: () {}),
            ),
          ],
        ),
      );
    });

    testWidgets('LxProgressBar and LxEmptyState — LTR dark', (
      WidgetTester tester,
    ) async {
      await expectGolden(
        tester,
        name: 'lx_progress_empty_ltr_dark',
        isDark: true,
        direction: TextDirection.ltr,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const LxProgressBar(
              value: 0.68,
              label: 'Project progress',
              trailingText: '68%',
            ),
            const SizedBox(height: 20),
            LxEmptyState(
              title: 'No orders yet',
              subtitle: 'New orders will appear here',
              action: LxButton(label: 'Create order', onPressed: () {}),
            ),
          ],
        ),
      );
    });
  });
}

/// Golden comparator that tolerates sub-pixel, cross-platform font
/// rasterization differences while still failing on visible regressions.
///
/// Mirrors the documented `_TolerantGoldenFileComparator` pattern in
/// `flutter_test` (`goldens.dart`): it loads the baseline bytes and compares
/// them through [GoldenFileComparator.compareLists].
class _TolerantGoldenComparator extends LocalFileComparator {
  _TolerantGoldenComparator(super.testFile);

  /// Maximum share of pixels allowed to differ between the fresh render and
  /// the checked-in baseline. The CI/Windows deltas observed are under 0.8%;
  /// a 1% budget gives headroom without masking actual regressions.
  static const double _precisionTolerance = 0.01;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    final passed = result.passed || result.diffPercent <= _precisionTolerance;
    if (passed) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
