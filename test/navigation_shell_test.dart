import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  final entries = <LxNavEntry>[
    const LxNavEntry(
      route: '/home',
      label: 'الرئيسية',
      icon: Icons.home_outlined,
      group: 'عام',
      groupIcon: Icons.grid_view_rounded,
      showInBottomNav: true,
    ),
    const LxNavEntry(
      route: '/orders',
      label: 'الطلبات',
      icon: Icons.receipt_outlined,
      group: 'العمليات',
      groupIcon: Icons.local_shipping_outlined,
      badge: '3',
      showInBottomNav: true,
      children: <LxNavEntry>[
        LxNavEntry(
          route: '/orders/new',
          label: 'طلب جديد',
          icon: Icons.add_rounded,
        ),
      ],
    ),
  ];

  testWidgets('LxWindowBar supports Windows & macOS layouts and callbacks', (
    WidgetTester tester,
  ) async {
    var minimized = false;
    var maximized = false;
    var closed = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: LxTheme.build(LxTokens.fallback.copyWith(useGoogleFonts: false)),
        home: Scaffold(
          body: Column(
            children: <Widget>[
              LxWindowBar(
                title: 'Logixa ERP Desktop',
                subtitle: 'v0.3.0',
                controlsStyle: LxWindowControlsStyle.windows,
                onMinimize: () => minimized = true,
                onMaximizeOrRestore: () => maximized = true,
                onClose: () => closed = true,
              ),
              const LxWindowBar(
                title: 'Logixa macOS',
                controlsStyle: LxWindowControlsStyle.macos,
                tone: LxWindowBarTone.brandDark,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Logixa ERP Desktop'), findsOneWidget);
    expect(find.text('Logixa macOS'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.remove_rounded));
    await tester.tap(find.byIcon(Icons.crop_square_rounded));
    await tester.tap(find.byIcon(Icons.close_rounded));
    expect(minimized, isTrue);
    expect(maximized, isTrue);
    expect(closed, isTrue);
  });

  testWidgets(
    'LxShell adapts across desktop accordion sidebar, drawer, and mobile bottom nav',
    (WidgetTester tester) async {
      String? navigatedTo;
      var themeToggled = false;

      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: LxShell(
            location: '/home',
            entries: entries,
            groups: const <String>['عام', 'العمليات'],
            brandTitle: 'Logixa',
            brandSubtitle: 'ERP',
            userLabel: 'Mostafa',
            userRole: 'مدير النظام',
            sidebarStyle: LxSidebarStyle.accordionCards,
            searchableSidebar: true,
            onThemeToggle: () => themeToggled = true,
            windowBar: const LxWindowBar(title: 'Logixa Window'),
            onNavigate: (String r) => navigatedTo = r,
            child: const Text('محتوى الكمبيوتر'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Logixa Window'), findsOneWidget);
      expect(find.byType(LxSidebar), findsOneWidget);
      expect(find.byType(LxNavbar), findsOneWidget);

      // Search inside sidebar filters items
      await tester.enterText(find.byType(TextField).first, 'الطلبات');
      await tester.pump();
      expect(
        find.byKey(const ValueKey<String>('lx_nav_/orders')),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pump();

      await tester.tap(find.text('الطلبات'));
      expect(navigatedTo, '/orders');

      await tester.tap(find.byIcon(Icons.dark_mode_rounded));
      expect(themeToggled, isTrue);

      // Mobile viewport hides desktop windowBar by default and renders bottom nav + drawer
      tester.view.physicalSize = const Size(420, 840);
      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: LxShell(
            location: '/home',
            entries: entries,
            groups: const <String>['عام', 'العمليات'],
            brandTitle: 'Logixa',
            brandSubtitle: 'ERP',
            useBottomNavOnMobile: true,
            windowBar: const LxWindowBar(title: 'Logixa Window'),
            onNavigate: (String r) => navigatedTo = r,
            child: const Text('محتوى الموبايل'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Logixa Window'), findsNothing);
      expect(find.byType(LxBottomNavBar), findsOneWidget);

      // Open mobile drawer, expand submenu and navigate
      navigatedTo = null;
      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text('الطلبات'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text('طلب جديد'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(navigatedTo, '/orders/new');
    },
  );

  testWidgets(
    'LxCommandPalette filters and executes with keyboard arrows and Enter',
    (WidgetTester tester) async {
      var executed = '';

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: LxCommandTrigger(
                  onTap: () => showLxCommandPalette(
                    context: context,
                    items: <LxCommandItem>[
                      LxCommandItem(
                        id: '1',
                        title: 'الأمر الأول',
                        onExecute: () => executed = '1',
                      ),
                      LxCommandItem(
                        id: '2',
                        title: 'فاتورة مبيعات',
                        onExecute: () => executed = '2',
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.byType(LxCommandTrigger));
      await tester.pumpAndSettle();
      expect(find.text('الأمر الأول'), findsOneWidget);
      expect(find.text('فاتورة مبيعات'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(executed, '2');
    },
  );

  testWidgets(
    'LxSidebar brandDark supports collapse, pin, and nested sub-menus',
    (WidgetTester tester) async {
      var collapsed = false;
      var pinned = true;
      String? navigated;

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Scaffold(
                body: Row(
                  children: <Widget>[
                    LxSidebar(
                      activeRoute: '/home',
                      entries: entries,
                      groups: const <String>['عام', 'العمليات'],
                      collapsed: collapsed,
                      pinned: pinned,
                      onToggleCollapse: () =>
                          setState(() => collapsed = !collapsed),
                      onTogglePin: () => setState(() => pinned = !pinned),
                      onNavigate: (String r) => navigated = r,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );

      // Expand nested child menu for /orders
      await tester.tap(find.text('الطلبات'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('طلب جديد'), findsOneWidget);
      await tester.tap(find.text('طلب جديد'));
      expect(navigated, '/orders/new');

      // Toggle pin & collapse
      await tester.tap(find.byIcon(Icons.push_pin_rounded));
      await tester.pump();
      expect(pinned, isFalse);

      await tester.tap(find.byIcon(Icons.keyboard_double_arrow_right_rounded));
      await tester.pump(const Duration(milliseconds: 300));
      expect(collapsed, isTrue);
    },
  );

  testWidgets(
    'LxNavbar supports optional Avatar dropdown menu and static avatar mode',
    (WidgetTester tester) async {
      String? chosenAction;

      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(
            LxTokens.fallback.copyWith(useGoogleFonts: false),
          ),
          home: Scaffold(
            body: Column(
              children: <Widget>[
                LxNavbar(
                  title: 'مع قائمة حساب',
                  userLabel: 'مصطفى',
                  userRole: 'مدير',
                  userMenuItems: const <LxActionMenuItem<String>>[
                    LxActionMenuItem<String>(
                      value: 'profile',
                      label: 'الملف الشخصي',
                      icon: Icons.person_outline_rounded,
                    ),
                    LxActionMenuItem<String>(
                      value: 'logout',
                      label: 'خروج',
                      isDanger: true,
                    ),
                  ],
                  onUserMenuSelected: (String v) => chosenAction = v,
                ),
                const LxNavbar(title: 'بدون قائمة حساب', userLabel: 'زائر'),
                LxBreadcrumbs(
                  items: <LxBreadcrumbItem>[
                    LxBreadcrumbItem(label: 'الرئيسية', onTap: () {}),
                    const LxBreadcrumbItem(label: 'العملاء'),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(LxBreadcrumbs), findsOneWidget);
      await tester.tap(find.text('مصطفى'));
      await tester.pumpAndSettle();

      expect(find.text('الملف الشخصي'), findsOneWidget);
      await tester.tap(find.text('الملف الشخصي'));
      await tester.pumpAndSettle();

      expect(chosenAction, 'profile');
    },
  );
}
