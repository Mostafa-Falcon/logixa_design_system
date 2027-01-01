import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

// 1x1 transparent PNG bytes for deterministic offline ImageProvider tests.
final Uint8List _kPng1x1 = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

Widget _wrap(Widget child) => MaterialApp(
  theme: LxTheme.build(LxTokens.fallback),
  home: Scaffold(body: child),
);

void main() {
  testWidgets(
    'LxTooltip renders child and exposes tooltip message + shortcut',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const LxTooltip(
            message: 'Search',
            shortcut: 'Ctrl+K',
            child: Icon(Icons.search),
          ),
        ),
      );

      expect(find.byIcon(Icons.search), findsOneWidget);
      final tooltip = tester.widget<Tooltip>(find.byType(Tooltip));
      expect(tooltip.richMessage?.toPlainText(), contains('Search'));
      expect(tooltip.richMessage?.toPlainText(), contains('Ctrl+K'));
    },
  );

  testWidgets('LxChip toggles selection and fires delete callback', (
    WidgetTester tester,
  ) async {
    var tapped = false;
    var deleted = false;
    await tester.pumpWidget(
      _wrap(
        LxChip(
          label: 'Urgent',
          selected: true,
          onTap: () => tapped = true,
          onDeleted: () => deleted = true,
        ),
      ),
    );

    expect(find.text('Urgent'), findsOneWidget);
    await tester.tap(find.text('Urgent'));
    expect(tapped, isTrue);

    await tester.tap(find.byIcon(Icons.close_rounded));
    expect(deleted, isTrue);
  });

  testWidgets(
    'LxImageGallery renders thumbnails and opens interactive lightbox',
    (WidgetTester tester) async {
      final items = <LxGalleryItem>[
        LxGalleryItem(
          imageProvider: MemoryImage(_kPng1x1),
          caption: 'First shot',
        ),
        LxGalleryItem(
          imageProvider: MemoryImage(_kPng1x1),
          caption: 'Second shot',
        ),
      ];

      await tester.pumpWidget(_wrap(LxImageGallery(items: items)));
      expect(find.byType(Image), findsNWidgets(2));

      await tester.tap(find.byType(InkWell).first);
      await tester.pumpAndSettle();

      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.text('First shot'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Second shot'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsNothing);
    },
  );

  testWidgets(
    'LxSliverList renders empty, error, loading, and virtualized items',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const CustomScrollView(
            slivers: <Widget>[
              LxSliverList<String>(
                items: <String>[],
                itemBuilder: _buildRow,
                emptyTitle: 'Nothing yet',
              ),
            ],
          ),
        ),
      );
      expect(find.text('Nothing yet'), findsOneWidget);

      var retried = false;
      await tester.pumpWidget(
        _wrap(
          CustomScrollView(
            slivers: <Widget>[
              LxSliverList<String>(
                items: const <String>[],
                itemBuilder: _buildRow,
                error: 'Load failed',
                onRetry: () => retried = true,
              ),
            ],
          ),
        ),
      );
      expect(find.text('Load failed'), findsOneWidget);
      await tester.tap(find.byType(LxButton));
      expect(retried, isTrue);

      var loadedMore = false;
      await tester.pumpWidget(
        _wrap(
          CustomScrollView(
            slivers: <Widget>[
              LxSliverList<String>(
                items: const <String>['Row A', 'Row B'],
                itemBuilder: _buildRow,
                hasMore: true,
                onLoadMore: () => loadedMore = true,
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Row A'), findsOneWidget);
      expect(find.text('Row B'), findsOneWidget);
      expect(loadedMore, isTrue);
    },
  );

  testWidgets(
    'LxButton only stretches to full width when expanded is enabled',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const Center(
            child: SizedBox(
              width: 800,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  LxButton(label: 'Short', onPressed: _noop),
                  LxButton(label: 'Wide', expanded: true, onPressed: _noop),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final shortButton = tester.getSize(
        find.ancestor(
          of: find.text('Short'),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final wideButton = tester.getSize(
        find.ancestor(
          of: find.text('Wide'),
          matching: find.byType(AnimatedContainer),
        ),
      );

      // A regular button hugs its label instead of inheriting the full width
      // of its parent, while the expanded variant fills the available space.
      expect(shortButton.width, lessThan(400));
      expect(wideButton.width, 800);
    },
  );
}

void _noop() {}

Widget _buildRow(BuildContext context, String item, int index) =>
    ListTile(title: Text(item));
