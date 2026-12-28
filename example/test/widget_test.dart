import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

import 'package:logixa_design_system_example/adaptive_panel.dart';
import 'package:logixa_design_system_example/component_catalog.dart';
import 'package:logixa_design_system_example/component_explorer.dart';
import 'package:logixa_design_system_example/component_playground.dart';
import 'package:logixa_design_system_example/main.dart';
import 'package:logixa_design_system_example/token_explorer_page.dart';

void main() {
  /// Gives the test surface enough vertical room for the playground controls
  /// and preview to lay out on-screen without relying on scroll offsets.
  void useTallSurface(WidgetTester tester, {double height = 3200}) {
    tester.view.physicalSize = Size(1200, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  /// Settles transitions without waiting for an indeterminate progress cycle
  /// (e.g. the gallery's Loading button), which would keep `pumpAndSettle`
  /// busy forever.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
  }

  test('component catalog has unique entries and source references', () {
    const items = LxComponentCatalog.items;
    expect(items, isNotEmpty);
    expect(items.map((item) => item.name).toSet().length, items.length);
    expect(items.every((item) => item.name.isNotEmpty), isTrue);
    expect(items.every((item) => item.category.isNotEmpty), isTrue);
    expect(items.every((item) => item.description.isNotEmpty), isTrue);
    expect(items.every((item) => item.file.isNotEmpty), isTrue);
    expect(items.every((item) => item.example.isNotEmpty), isTrue);
  });

  testWidgets('GalleryApp smoke test', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const GalleryApp());
    expect(find.byType(GalleryApp), findsOneWidget);
  });

  testWidgets('Component explorer exposes source and API copy actions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: ComponentExplorer())),
      ),
    );
    // The tile lives below the fold; bring it into view before tapping.
    await tester.ensureVisible(find.text('LxButton').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('LxButton').first);
    await tester.pumpAndSettle();
    expect(find.text('Copy source path'), findsOneWidget);
    expect(find.text('Copy API usage'), findsOneWidget);
  });

  testWidgets('Component playground renders live preview and code', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: ComponentPlayground()),
        ),
      ),
    );

    expect(find.text('LX Component Playground'), findsOneWidget);
    expect(find.text('Live preview'), findsOneWidget);
    expect(find.text('Generated usage'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.textContaining('Catalog:'), findsOneWidget);
    expect(find.byTooltip('Export preview as PNG'), findsOneWidget);
    expect(find.byType(RepaintBoundary), findsWidgets);
  });

  testWidgets(
    'Playground variant gallery covers card, input and avatar variants',
    (WidgetTester tester) async {
      useTallSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: ComponentPlayground()),
          ),
        ),
      );
      await tester.tap(find.text('Show variants gallery'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final selector = find.byType(DropdownButtonFormField<String>).first;
      await tester.tap(selector);
      await settle(tester);
      await tester.tap(find.text('Card').last);
      await settle(tester);
      expect(find.text('Surface appearance'), findsWidgets);

      await tester.tap(selector);
      await settle(tester);
      await tester.tap(find.text('Input').last);
      await settle(tester);
      expect(find.text('outlined'), findsWidgets);

      await tester.tap(selector);
      await settle(tester);
      await tester.tap(find.text('Avatar').last);
      await settle(tester);
      expect(find.text('76 px'), findsOneWidget);
    },
  );

  testWidgets('Playground exposes additional live component previews', (
    WidgetTester tester,
  ) async {
    useTallSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: ComponentPlayground()),
        ),
      ),
    );

    // The viewport control adds a second dropdown; target the component one.
    final selector = find.byType(DropdownButtonFormField<String>).first;
    await tester.tap(selector);
    await settle(tester);
    await tester.tap(find.text('Progress').last);
    await settle(tester);
    expect(find.text('Project progress'), findsOneWidget);

    await tester.tap(selector);
    await settle(tester);
    await tester.tap(find.text('Status').last);
    await settle(tester);
    expect(find.text('SUCCESS'), findsOneWidget);
  });

  testWidgets(
    'Playground gallery covers segmented, tabs, pagination and radio states',
    (WidgetTester tester) async {
      useTallSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: ComponentPlayground()),
          ),
        ),
      );
      await tester.tap(find.text('Show variants gallery'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final selector = find.byType(DropdownButtonFormField<String>).first;

      for (final component in [
        'Segmented',
        'Tabs',
        'Pagination',
        'Radio Group',
      ]) {
        await tester.tap(selector);
        await settle(tester);
        await tester.tap(find.text(component).last);
        await settle(tester);
        if (component == 'Segmented') {
          expect(find.text('Selected: Activity'), findsOneWidget);
        }
        if (component == 'Tabs') {
          expect(find.text('Settings'), findsWidgets);
        }
        if (component == 'Pagination') {
          expect(find.text('Page 8 of 8'), findsOneWidget);
        }
        if (component == 'Radio Group') {
          expect(find.textContaining('YEARLY'), findsOneWidget);
        }
      }
    },
  );

  testWidgets(
    'Playground renders empty state, skeleton and info row previews',
    (WidgetTester tester) async {
      useTallSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: ComponentPlayground()),
          ),
        ),
      );

      final selector = find.byType(DropdownButtonFormField<String>).first;
      await tester.tap(selector);
      await settle(tester);
      await tester.tap(find.text('Empty State').last);
      await settle(tester);
      expect(find.text('No projects yet'), findsOneWidget);

      await tester.tap(selector);
      await settle(tester);
      await tester.tap(find.text('Skeleton').last);
      await tester.pump();
      expect(find.byType(LxSkeletonCard), findsOneWidget);

      await tester.tap(selector);
      await settle(tester);
      await tester.tap(find.text('Info Row').last);
      await settle(tester);
      expect(find.text('Workspace status'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
    },
  );

  testWidgets('Playground exposes RTL preview control', (
    WidgetTester tester,
  ) async {
    useTallSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: ComponentPlayground()),
        ),
      ),
    );
    expect(find.text('RTL preview'), findsOneWidget);
    await tester.tap(find.text('RTL preview'));
    await settle(tester);
    expect(find.byType(Directionality), findsWidgets);
  });

  testWidgets(
    'Playground previews date, dropdown, radio, tabs and pagination',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: ComponentPlayground()),
          ),
        ),
      );

      final selector = find.byType(DropdownButtonFormField<String>).first;
      Future<void> select(String name) async {
        await tester.tap(selector);
        await settle(tester);
        await tester.tap(find.text(name).last);
        await settle(tester);
      }

      await select('Date Picker');
      expect(find.byType(LxDatePickerField), findsOneWidget);
      await select('Dropdown');
      expect(find.byType(LxDropdown<String>), findsOneWidget);
      await select('Radio Group');
      expect(find.byType(LxRadioGroup<String>), findsOneWidget);
      await select('Tabs');
      expect(find.byType(LxTabs), findsOneWidget);
      await select('Pagination');
      expect(find.byType(LxPagination), findsOneWidget);
      await select('Breadcrumbs');
      expect(find.byType(LxBreadcrumbs), findsOneWidget);
      await select('Search Bar');
      expect(find.byType(LxSearchBar), findsOneWidget);
      await select('Error State');
      expect(find.byType(LxErrorState), findsOneWidget);
      await select('Form Section');
      expect(find.byType(LxFormSection), findsOneWidget);
      await select('Page Header');
      expect(find.byType(LxPageHeader), findsWidgets);
    },
  );

  testWidgets('Component explorer supports search and category catalog', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: ComponentExplorer())),
      ),
    );

    expect(find.text('LX Component Explorer'), findsOneWidget);
    expect(find.text('LxButton'), findsOneWidget);
    expect(find.text('Forms'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'LxOtpInput');
    await tester.pumpAndSettle();
    expect(find.text('LxOtpInput'), findsWidgets);
    expect(find.text('LxButton'), findsNothing);
  });

  testWidgets(
    'Playground supports appearance, viewport and variant gallery controls',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: ComponentPlayground()),
          ),
        ),
      );

      expect(find.text('Dark preview'), findsOneWidget);
      expect(find.text('Preview viewport'), findsOneWidget);
      expect(find.text('Reduced motion'), findsOneWidget);
      expect(find.text('High contrast'), findsOneWidget);
      await tester.tap(find.text('Dark preview'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('High contrast'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reduced motion'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show variants gallery'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('primary'), findsWidgets);
      expect(find.text('secondary'), findsWidgets);
    },
  );

  testWidgets(
    'variants gallery includes input validation states and button sizes',
    (WidgetTester tester) async {
      useTallSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: ComponentPlayground()),
          ),
        ),
      );
      await tester.tap(find.text('Show variants gallery'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final selector = find.byType(DropdownButtonFormField<String>).first;
      await tester.tap(selector);
      await settle(tester);
      await tester.tap(find.text('Input').last);
      await settle(tester);
      expect(find.text('success state'), findsOneWidget);
      expect(find.text('error state'), findsOneWidget);

      await tester.tap(selector);
      await settle(tester);
      await tester.tap(find.text('Button').last);
      await settle(tester);
      expect(find.text('small size'), findsOneWidget);
      expect(find.text('medium size'), findsOneWidget);
      expect(find.text('large size'), findsOneWidget);
    },
  );

  testWidgets('Token explorer exports live tokens and opens the JSON dialog', (
    WidgetTester tester,
  ) async {
    useTallSurface(tester, height: 2600);
    final controller = LxThemeController()..setDark(true);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      LxThemeScope(
        controller: controller,
        child: AnimatedBuilder(
          animation: controller,
          builder: (BuildContext context, Widget? _) => MaterialApp(
            theme: controller.themeData,
            home: const Scaffold(
              body: SingleChildScrollView(child: TokenExplorerPage()),
            ),
          ),
        ),
      ),
    );
    await settle(tester);

    expect(find.text('LX Token Explorer'), findsOneWidget);
    expect(find.text('Color roles'), findsOneWidget);
    expect(find.text(':root'), findsOneWidget);
    // The JSON preview must reflect the live dark palette export.
    final preview = tester.widget<SelectableText>(
      find.byWidgetPredicate(
        (Widget w) =>
            w is SelectableText &&
            (w.data ?? '').contains('"schemaVersion": "1.0.0"') &&
            (w.data ?? '').contains('"theme"'),
      ),
    );
    expect(preview.data, contains('"name": "Logixa Live Theme"'));
    final document = controller.tokens.toUniversalTokenDocument();
    expect(document.tokens['color'], isNotNull);

    await tester.tap(find.text('عرض JSON'));
    await settle(tester);
    expect(find.text('Universal Tokens JSON (schema 1.0.0)'), findsOneWidget);
    expect(find.textContaining('"designPreset"'), findsWidgets);
    await tester.tap(find.text('Close'));
    await settle(tester);
    expect(find.text('Universal Tokens JSON (schema 1.0.0)'), findsNothing);
  });

  testWidgets(
    'Adaptive panel reflects policy overrides in the resolved scope',
    (WidgetTester tester) async {
      useTallSurface(tester, height: 1800);
      var policy = LxAdaptivePolicy.standard;
      var highContrast = false;
      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                LxThemeScope(
                  controller: LxThemeController(),
                  child: Scaffold(
                    body: LxAdaptiveScope(
                      policy: policy,
                      child: SingleChildScrollView(
                        child: AdaptivePanel(
                          policy: policy,
                          preferReducedMotion: policy.preferReducedMotion,
                          onPolicyChanged: (LxAdaptivePolicy value) =>
                              setState(() => policy = value),
                          highContrast: highContrast,
                          onHighContrastChanged: (bool value) =>
                              setState(() => highContrast = value),
                        ),
                      ),
                    ),
                  ),
                ),
          ),
        ),
      );
      await settle(tester);
      expect(find.text('LX Adaptive Engine'), findsOneWidget);
      // Loading a desktop-size test surface resolves to full fidelity.
      expect(find.textContaining('performance: '), findsOneWidget);

      // Flipping the compact density switch updates the policy and the chips.
      final switches = find.byType(LxSwitch);
      expect(switches, findsNWidgets(3));
      await tester.tap(switches.at(1));
      await settle(tester);
      expect(policy.preferCompactDensity, isTrue);
      await tester.tap(switches.at(2));
      await settle(tester);
      expect(highContrast, isTrue);
      await tester.tap(switches.at(0));
      await settle(tester);
      expect(policy.preferReducedMotion, isTrue);
      expect(find.text('motion: off'), findsOneWidget);
    },
  );

  testWidgets('Gallery reaches the token explorer and theme studio routes', (
    WidgetTester tester,
  ) async {
    useTallSurface(tester, height: 3600);
    tester.view.physicalSize = const Size(1920, 3600);
    await tester.pumpWidget(const GalleryApp());
    await settle(tester);

    // Open the global command palette with its default keyboard shortcut.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    expect(find.text('مستكشف التوكنز'), findsWidgets);
    await tester.tap(find.text('مستكشف التوكنز').last);
    await settle(tester);
    expect(find.text('LX Token Explorer'), findsOneWidget);

    // Re-open the palette and jump to the Theme Studio.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    await tester.tap(find.text('استوديو الثيمات').last);
    await settle(tester);
    expect(find.text('LX Theme Studio'), findsOneWidget);
    expect(find.text('LX Adaptive Engine'), findsOneWidget);
  });

  testWidgets('View templates showcase renders dashboard, auth and table', (
    WidgetTester tester,
  ) async {
    useTallSurface(tester, height: 1800);
    tester.view.physicalSize = const Size(1600, 1800);
    await tester.pumpWidget(const GalleryApp());
    await settle(tester);

    // Reach the page template showcase through the global command palette.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    await tester.tap(find.text('قوالب الصفحات').last);
    await settle(tester);

    expect(find.text('View templates'), findsOneWidget);
    expect(find.text('Operations dashboard'), findsOneWidget);
    expect(find.text('Revenue'), findsWidgets);

    await tester.tap(find.text('Enterprise table'));
    await settle(tester);
    expect(find.text('Invoices'), findsOneWidget);
  });
}
