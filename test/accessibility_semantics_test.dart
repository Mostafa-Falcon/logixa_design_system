import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// Host wrapper mirroring consumer apps on the bundled light fallback tokens.
Widget _host(Widget child) => MaterialApp(
  theme: LxTheme.build(LxTokens.fallback),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  group('Semantics coverage', () {
    testWidgets('LxBadge announces the unread count once', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const LxBadge(count: 3, child: Icon(Icons.inbox_rounded))),
      );
      final node = tester.getSemantics(find.byType(LxBadge));
      expect(node.value, '3 unread');
      handle.dispose();
    });

    testWidgets('LxStatCard exposes a combined KPI label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const LxStatCard(
            title: 'Revenue',
            value: '12,400',
            icon: Icons.payments_rounded,
            trend: '+12%',
          ),
        ),
      );
      expect(
        find.bySemanticsLabel('Revenue, 12,400, +12% increase'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('LxPageHeader is flagged as a heading', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const LxPageHeader(
            title: 'Orders',
            subtitle: 'Manage all orders',
            badge: 'New',
          ),
        ),
      );
      final node = tester.getSemantics(find.bySemanticsLabel(RegExp('Orders')));
      expect(node.flagsCollection.isHeader, isTrue);
      expect(node.label, contains('Orders'));
      handle.dispose();
    });

    testWidgets('LxDataTable loading state is announced as a live region', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const LxDataTable(
            columns: <String>['Name'],
            rows: <DataRow>[],
            emptyTitle: 'Nothing',
            loading: true,
          ),
        ),
      );
      expect(find.bySemanticsLabel('Loading table'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('LxDatePickerField exposes a clear-date action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          LxDatePickerField(
            label: 'Due date',
            value: DateTime(2026, 12, 27),
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.bySemanticsLabel('Clear Due date'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('LxSegmentedControl announces selected state per option', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          LxSegmentedControl<String>(
            options: const <LxSegmentOption<String>>[
              LxSegmentOption(value: 'day', label: 'Day'),
              LxSegmentOption(value: 'week', label: 'Week'),
            ],
            selected: 'week',
            onChanged: (_) {},
          ),
        ),
      );
      // One node represents both the week pill and its selected state.
      final week = tester.getSemantics(find.bySemanticsLabel('Week'));
      expect(week.label, 'Week');
      expect(week.flagsCollection.isButton, isTrue);
      expect(week.flagsCollection.isSelected, Tristate.isTrue);
      expect(week.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      handle.dispose();
    });

    testWidgets('LxPagination labels previous and next page controls', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          LxPagination(currentPage: 2, totalPages: 5, onPageChanged: (_) {}),
        ),
      );
      expect(find.bySemanticsLabel('Previous page'), findsOneWidget);
      expect(find.bySemanticsLabel('Next page'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('LxPagination marks the active page as selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          LxPagination(currentPage: 3, totalPages: 5, onPageChanged: (_) {}),
        ),
      );
      final active = tester.getSemantics(find.bySemanticsLabel('Page 3'));
      expect(active.flagsCollection.isSelected, Tristate.isTrue);
      final other = tester.getSemantics(find.bySemanticsLabel('Page 1'));
      expect(other.flagsCollection.isSelected, Tristate.isFalse);
      handle.dispose();
    });

    testWidgets(
      'LxPagination exposes a disabled previous control on page one',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            LxPagination(currentPage: 1, totalPages: 5, onPageChanged: (_) {}),
          ),
        );
        final previous = tester.getSemantics(
          find.bySemanticsLabel('Previous page'),
        );
        expect(previous.flagsCollection.isEnabled, Tristate.isFalse);
        handle.dispose();
      },
    );

    testWidgets('LxListTile merges title, subtitle and badge into one label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const LxListTile(
            title: 'Notifications',
            subtitle: 'Manage alerts',
            badge: '3',
            onTap: _noop,
          ),
        ),
      );
      expect(
        find.bySemanticsLabel('Notifications, Manage alerts, 3'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('LxListTile is flagged as a button when tappable', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const LxListTile(title: 'Profile', onTap: _noop)),
      );
      final node = tester.getSemantics(find.bySemanticsLabel('Profile'));
      expect(node.flagsCollection.isButton, isTrue);
      handle.dispose();
    });

    testWidgets('LxBreadcrumbs labels crumbs and selects the current page', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const LxBreadcrumbs(
            items: <LxBreadcrumbItem>[
              LxBreadcrumbItem(label: 'Home', onTap: _noop),
              LxBreadcrumbItem(label: 'Orders'),
            ],
          ),
        ),
      );
      final home = tester.getSemantics(find.bySemanticsLabel('Home'));
      expect(home.flagsCollection.isButton, isTrue);
      expect(home.flagsCollection.isSelected, Tristate.isFalse);
      final current = tester.getSemantics(find.bySemanticsLabel('Orders'));
      expect(current.flagsCollection.isSelected, Tristate.isTrue);
      expect(current.flagsCollection.isButton, isFalse);
      handle.dispose();
    });

    testWidgets('LxSearchBar exposes its hint as the field label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const LxSearchBar(hint: 'Search orders')));
      expect(find.bySemanticsLabel('Search orders'), findsOneWidget);
      handle.dispose();
    });

    testWidgets(
      'LxSearchBar exposes a labelled clear action once it has text',
      (tester) async {
        final handle = tester.ensureSemantics();
        final controller = TextEditingController(text: 'abc');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _host(LxSearchBar(hint: 'Search', controller: controller)),
        );
        expect(find.bySemanticsLabel('Clear search'), findsOneWidget);
        handle.dispose();
      },
    );

    testWidgets(
      'LxAvatar is announced as a button with its name and presence',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            const LxAvatar(
              name: 'Mona Salem',
              showOnlineDot: true,
              onTap: _noop,
            ),
          ),
        );
        final node = tester.getSemantics(
          find.bySemanticsLabel('Mona Salem, online'),
        );
        expect(node.flagsCollection.isButton, isTrue);
        handle.dispose();
      },
    );

    testWidgets(
      'LxAvatarGroup folds the overflow count into one button label',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            const LxAvatarGroup(
              names: <String>['A', 'B', 'C', 'D', 'E'],
              maxVisible: 3,
              onTap: _noop,
            ),
          ),
        );
        final node = tester.getSemantics(
          find.bySemanticsLabel('A, B, C, and 2 more'),
        );
        expect(node.flagsCollection.isButton, isTrue);
        handle.dispose();
      },
    );

    testWidgets('LxCard is flagged as a button only when tappable', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const Column(
            children: <Widget>[
              LxCard(child: Text('Static')),
              LxCard(onTap: _noop, child: Text('Actionable')),
            ],
          ),
        ),
      );
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Actionable'))
            .flagsCollection
            .isButton,
        isTrue,
      );
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Static'))
            .flagsCollection
            .isButton,
        isFalse,
      );
      handle.dispose();
    });

    testWidgets('LxCard uses its semanticLabel for the accessible name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const LxCard(
            onTap: _noop,
            semanticLabel: 'Open invoice',
            child: Text('INV-1'),
          ),
        ),
      );
      expect(find.bySemanticsLabel(RegExp('Open invoice')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('LxErrorState marks its title as a heading', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const LxErrorState(title: 'Connection lost', subtitle: 'Try again'),
        ),
      );
      final node = tester.getSemantics(
        find.bySemanticsLabel('Connection lost'),
      );
      expect(node.flagsCollection.isHeader, isTrue);
      handle.dispose();
    });

    testWidgets('LxOfflineBanner announces itself as a live region', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const LxOfflineBanner(isOffline: true, message: 'You are offline'),
        ),
      );
      final node = tester.getSemantics(
        find.bySemanticsLabel(RegExp('offline')),
      );
      expect(node.flagsCollection.isLiveRegion, isTrue);
      handle.dispose();
    });

    testWidgets('LxBottomNavBar marks the active destination as selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          LxBottomNavBar(
            entries: const <LxNavEntry>[
              LxNavEntry(
                label: 'Home',
                icon: Icons.home_rounded,
                route: '/home',
              ),
              LxNavEntry(
                label: 'Orders',
                icon: Icons.receipt_long_rounded,
                route: '/orders',
                badge: '5',
              ),
            ],
            activeRoute: '/home',
            onNavigate: (_) {},
          ),
        ),
      );
      final home = tester.getSemantics(find.bySemanticsLabel('Home'));
      expect(home.flagsCollection.isButton, isTrue);
      expect(home.flagsCollection.isSelected, Tristate.isTrue);
      await tester.pumpAndSettle();
      final orders = tester.getSemantics(
        find.bySemanticsLabel('Orders, 5 new'),
      );
      expect(orders.flagsCollection.isSelected, Tristate.isFalse);
      handle.dispose();
    });

    testWidgets('LxCategoryChipBar marks the active filter as selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          LxCategoryChipBar<String>(
            items: const <LxCategoryItem<String>>[
              LxCategoryItem(value: 'all', label: 'All', count: '12'),
              LxCategoryItem(value: 'open', label: 'Open', count: '3'),
            ],
            selected: 'open',
            onSelected: (_) {},
          ),
        ),
      );
      final open = tester.getSemantics(find.bySemanticsLabel('Open, 3'));
      expect(open.flagsCollection.isButton, isTrue);
      expect(open.flagsCollection.isSelected, Tristate.isTrue);
      final all = tester.getSemantics(find.bySemanticsLabel('All, 12'));
      expect(all.flagsCollection.isSelected, Tristate.isFalse);
      handle.dispose();
    });

    testWidgets('LxExpansionCard exposes its expanded state as a button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const LxExpansionCard(
            title: 'Invoice details',
            subtitle: 'Line items',
            child: Text('Body'),
          ),
        ),
      );
      final collapsed = tester.getSemantics(
        find.bySemanticsLabel('Invoice details, Line items'),
      );
      expect(collapsed.flagsCollection.isButton, isTrue);
      expect(collapsed.flagsCollection.isExpanded, Tristate.isFalse);
      await tester.tap(find.text('Invoice details'));
      await tester.pumpAndSettle();
      final expanded = tester.getSemantics(
        find.bySemanticsLabel('Invoice details, Line items'),
      );
      expect(expanded.flagsCollection.isExpanded, Tristate.isTrue);
      handle.dispose();
    });

    testWidgets('LxConversationTile merges the row into one announcement', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const LxConversationTile(
            name: 'Mona Salem',
            lastMessage: 'See you at 5',
            time: '14:20',
            unreadCount: 2,
            onTap: _noop,
          ),
        ),
      );
      final node = tester.getSemantics(
        find.bySemanticsLabel('Mona Salem, 2 unread, See you at 5, 14:20'),
      );
      expect(node.flagsCollection.isButton, isTrue);
      handle.dispose();
    });

    testWidgets('LxSpeedDial labels its trigger and expanded actions', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const LxSpeedDial(
            tooltip: 'Quick actions',
            actions: <LxSpeedDialAction>[
              LxSpeedDialAction(
                label: 'New invoice',
                icon: Icons.add_rounded,
                onTap: _noop,
              ),
            ],
          ),
        ),
      );
      final trigger = tester.getSemantics(
        find.bySemanticsLabel('Quick actions'),
      );
      expect(trigger.flagsCollection.isButton, isTrue);
      expect(trigger.flagsCollection.isExpanded, Tristate.isFalse);
      await tester.tap(find.bySemanticsLabel('Quick actions'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('New invoice'), findsOneWidget);
      handle.dispose();
    });

    testWidgets(
      'LxQuantityStepper labels its decrement and increment buttons',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(LxQuantityStepper(quantity: 2, onChanged: (_) {})),
        );
        final dec = tester.getSemantics(
          find.bySemanticsLabel('Decrease quantity'),
        );
        expect(dec.flagsCollection.isButton, isTrue);
        expect(dec.flagsCollection.isEnabled, Tristate.isTrue);
        final inc = tester.getSemantics(
          find.bySemanticsLabel('Increase quantity'),
        );
        expect(inc.flagsCollection.isButton, isTrue);
        handle.dispose();
      },
    );

    testWidgets('LxRatingStars announces the aggregate rating when read-only', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const LxRatingStars(rating: 4.5, reviewCount: 128)),
      );
      expect(
        find.bySemanticsLabel('Rating 4.5 out of 5, 128 reviews'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('LxRatingStars exposes selectable star buttons when editable', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(LxRatingStars(rating: 3, onChanged: (_) {})),
      );
      final third = tester.getSemantics(find.bySemanticsLabel('3 stars'));
      expect(third.flagsCollection.isButton, isTrue);
      expect(third.flagsCollection.isSelected, Tristate.isTrue);
      final first = tester.getSemantics(find.bySemanticsLabel('1 star'));
      expect(first.flagsCollection.isSelected, Tristate.isTrue);
      handle.dispose();
    });

    testWidgets('LxProductCard announces the favourite toggle state', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const LxProductCard(
            title: 'Desk lamp',
            price: '199',
            onFavoriteTap: _noop,
          ),
        ),
      );
      final node = tester.getSemantics(
        find.bySemanticsLabel('Add Desk lamp to favourites'),
      );
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.flagsCollection.isSelected, Tristate.isFalse);
      handle.dispose();
    });

    testWidgets('LxProductCard reports a favourite item as selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const LxProductCard(
            title: 'Desk lamp',
            price: '199',
            isFavorite: true,
            onFavoriteTap: _noop,
          ),
        ),
      );
      final node = tester.getSemantics(
        find.bySemanticsLabel('Remove Desk lamp from favourites'),
      );
      expect(node.flagsCollection.isSelected, Tristate.isTrue);
      handle.dispose();
    });

    testWidgets('LxSignaturePad exposes its label and hint semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final controller = LxSignatureController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          LxSignaturePad(
            controller: controller,
            label: 'Delivery signature',
            hint: 'Sign here',
          ),
        ),
      );
      final node = tester.getSemantics(
        find.bySemanticsLabel('Delivery signature'),
      );
      expect(node.label, 'Delivery signature');
      expect(node.hint, 'Sign here');
      handle.dispose();
    });
  });
}

void _noop() {}
