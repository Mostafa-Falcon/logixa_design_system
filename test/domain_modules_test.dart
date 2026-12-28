import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// Host wrapper mirroring how consumer apps mount the design system on the
/// bundled light fallback tokens so no external fixture is required.
Widget _host(Widget child, {bool scrollable = true}) => MaterialApp(
  theme: LxTheme.build(LxTokens.fallback),
  home: Scaffold(
    body: scrollable
        ? SingleChildScrollView(padding: const EdgeInsets.all(16), child: child)
        : child,
  ),
);

void _ignore(Set<String> _) {}

void main() {
  group('LxColorPicker', () {
    test('converts Color to #AARRGGBB and parses short/long hex', () {
      expect(lxColorToHex(const Color(0xFF112233)), '#FF112233');
      expect(lxColorFromHex('#FF112233'), const Color(0xFF112233));
      expect(lxColorFromHex('#112233'), const Color(0xFF112233));
      expect(lxColorFromHex('#abc'), const Color(0xFFAABBCC));
      expect(lxColorFromHex('not-a-color'), isNull);
      expect(lxColorFromHex('#12'), isNull);
    });

    testWidgets('renders sliders and hex field and reports changes', (
      tester,
    ) async {
      final changes = <Color>[];
      await tester.pumpWidget(
        _host(
          LxColorPicker(
            initialColor: const Color(0xFF336699),
            onChanged: changes.add,
          ),
        ),
      );
      expect(find.byType(Slider), findsNWidgets(3));
      expect(find.byType(TextField), findsOneWidget);

      // Editing the hex field should emit the parsed colour.
      await tester.enterText(find.byType(TextField), '#FF0000');
      await tester.pump();
      expect(changes, isNotEmpty);
      expect(changes.last, const Color(0xFFFF0000));
    });

    testWidgets('showAlpha adds opacity slider, compact hides header', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          LxColorPicker(
            initialColor: const Color(0xFF336699),
            onChanged: (_) {},
            showAlpha: true,
            compact: true,
          ),
        ),
      );
      expect(find.byType(Slider), findsNWidgets(4));
    });

    testWidgets('dialog Apply returns the latest selected colour', (
      tester,
    ) async {
      Color? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: LxTheme.build(LxTokens.fallback),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    result = await showLxColorPickerDialog(
                      context,
                      initialColor: const Color(0xFF336699),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '#00FF00');
      await tester.pump();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(result, const Color(0xFF00FF00));
    });

    testWidgets('gradient editor reports angle changes', (tester) async {
      final calls = <double>[];
      await tester.pumpWidget(
        _host(
          LxGradientEditor(
            startColor: const Color(0xFF000000),
            endColor: const Color(0xFFFFFFFF),
            angle: 90,
            onChanged: (_, _, angle) => calls.add(angle),
          ),
        ),
      );
      expect(find.byType(Slider), findsOneWidget);
      await tester.drag(find.byType(Slider), const Offset(60, 0));
      await tester.pump();
      expect(calls, isNotEmpty);
    });
  });

  group('LxMarkdown', () {
    testWidgets('renders headings, lists, quotes and inline formatting', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const LxMarkdown(
            data:
                '# Title\n'
                '\n'
                'Hello **bold** and *italic* and `code`.\n'
                '\n'
                '- first item\n'
                '- second item\n'
                '\n'
                '> quoted line\n'
                '\n'
                '```\n'
                'final x = 1;\n'
                '```',
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Title'), findsOneWidget);
      expect(find.textContaining('first item'), findsOneWidget);
      expect(find.textContaining('quoted line'), findsOneWidget);
      expect(find.textContaining('final x = 1;'), findsOneWidget);
    });

    testWidgets('invokes onLinkTap for markdown links', (tester) async {
      final tapped = <String>[];
      await tester.pumpWidget(
        _host(
          LxMarkdown(
            data: 'Visit [docs](https://logixa.example) now.',
            onLinkTap: tapped.add,
          ),
        ),
      );
      await tester.tap(find.text('docs'));
      expect(tapped, ['https://logixa.example']);
    });

    testWidgets('editor toolbar wraps selection in bold markers', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'hello')
        ..selection = const TextSelection(baseOffset: 0, extentOffset: 5);
      addTearDown(controller.dispose);
      await tester.pumpWidget(_host(LxMarkdownEditor(controller: controller)));
      expect(find.byType(TextField), findsOneWidget);

      // Wrap the whole text using the bold toolbar button.
      final boldIcon = find.byIcon(Icons.format_bold_rounded);
      expect(boldIcon, findsOneWidget);
      await tester.tap(boldIcon);
      await tester.pump();
      expect(controller.text, '**hello**');
    });

    testWidgets('editor preview stays hidden when showPreview is false', (
      tester,
    ) async {
      final controller = TextEditingController(text: '# Hello');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(LxMarkdownEditor(controller: controller, showPreview: false)),
      );
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(LxMarkdown), findsNothing);
    });
  });

  group('LxAudioWaveform', () {
    testWidgets('renders seeding bars, controls and seeks on tap', (
      tester,
    ) async {
      final seeks = <double>[];
      final toggles = <bool>[];
      await tester.pumpWidget(
        _host(
          LxAudioWaveform(
            progress: 0.25,
            duration: const Duration(seconds: 90),
            title: 'Episode 1',
            onSeek: seeks.add,
            onPlayPause: toggles.add,
          ),
        ),
      );
      expect(find.text('Episode 1'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.play_arrow_rounded));
      expect(toggles, [true]);

      // Tap near the middle of the waveform gesture area to seek.
      final gesture = find.descendant(
        of: find.byType(LxAudioWaveform),
        matching: find.byType(GestureDetector),
      );
      final box = tester.getRect(gesture.first);
      await tester.tapAt(Offset(box.left + box.width * 0.5, box.center.dy));
      expect(seeks, isNotEmpty);
      expect(seeks.last, closeTo(0.5, 0.1));
    });

    testWidgets('loading and error states swap in the right affordances', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const LxAudioWaveform(state: LxMediaState.loading)),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpWidget(
        _host(const LxAudioWaveform(state: LxMediaState.error)),
      );
      expect(find.text('Could not load audio'), findsOneWidget);
    });
  });

  group('LxVideoSurface', () {
    testWidgets('shows play button, poster and emits play toggles', (
      tester,
    ) async {
      final toggles = <bool>[];
      await tester.pumpWidget(
        _host(
          LxVideoSurface(
            poster: const ColoredBox(color: Color(0xFF222222)),
            progress: 0.4,
            duration: const Duration(seconds: 120),
            title: 'Demo clip',
            onPlayPause: toggles.add,
          ),
          scrollable: false,
        ),
      );
      expect(find.text('Demo clip'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsNWidgets(2));

      await tester.tap(find.byIcon(Icons.play_arrow_rounded).first);
      expect(toggles, [true]);
    });

    testWidgets('error state replaces the frame with the error label', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const LxVideoSurface(state: LxMediaState.error),
          scrollable: false,
        ),
      );
      expect(find.text('Video unavailable'), findsOneWidget);
    });
  });

  group('LxAdvancedFilterBuilder', () {
    const fields = <LxFilterField>[
      LxFilterField(
        id: 'status',
        label: 'Status',
        valueOptions: ['Active', 'Paused'],
      ),
      LxFilterField(id: 'name', label: 'Name'),
    ];

    test('condition summary reflects operator and bounds', () {
      const cond = LxFilterCondition(
        id: 'c1',
        field: 'status',
        fieldLabel: 'Status',
        operator: LxFilterOperator.equals,
        value: 'Active',
      );
      expect(cond.summary, 'Status is Active');
      expect(cond.needsValue, isTrue);
      expect(cond.needsSecondValue, isFalse);

      const between = LxFilterCondition(
        id: 'c2',
        field: 'amount',
        fieldLabel: 'Amount',
        operator: LxFilterOperator.between,
        value: '10',
        secondValue: '20',
      );
      expect(between.summary, 'Amount between 10 – 20');
      expect(between.needsSecondValue, isTrue);

      const empty = LxFilterCondition(
        id: 'c3',
        field: 'name',
        fieldLabel: 'Name',
        operator: LxFilterOperator.isEmpty,
      );
      expect(empty.summary, 'Name is empty');
      expect(empty.needsValue, isFalse);
    });

    testWidgets('shows empty label, existing chips and clear all action', (
      tester,
    ) async {
      var cleared = false;
      await tester.pumpWidget(
        _host(
          LxAdvancedFilterBuilder(
            fields: fields,
            conditions: const <LxFilterCondition>[],
            onChanged: (_) {},
            onClear: () => cleared = true,
          ),
        ),
      );
      expect(find.text('No filters applied'), findsOneWidget);
      expect(find.byType(InputChip), findsNothing);

      // Clear all is only offered while filters exist.
      expect(find.text('Clear all'), findsNothing);
      expect(find.text('Add filter'), findsOneWidget);
      expect(find.text('Apply filters'), findsNothing);
      expect(cleared, isFalse);
    });

    testWidgets('clear all is offered when filters exist and fires onClear', (
      tester,
    ) async {
      var cleared = false;
      await tester.pumpWidget(
        _host(
          LxAdvancedFilterBuilder(
            fields: fields,
            conditions: const <LxFilterCondition>[
              LxFilterCondition(
                id: 'c1',
                field: 'status',
                fieldLabel: 'Status',
                operator: LxFilterOperator.equals,
                value: 'Active',
              ),
            ],
            onChanged: (_) {},
            onClear: () => cleared = true,
          ),
        ),
      );
      await tester.tap(find.text('Clear all'));
      expect(cleared, isTrue);
    });

    testWidgets('renders a chip for each condition and removes on delete', (
      tester,
    ) async {
      var latest = <LxFilterCondition>[];
      await tester.pumpWidget(
        _host(
          LxAdvancedFilterBuilder(
            fields: fields,
            conditions: const <LxFilterCondition>[
              LxFilterCondition(
                id: 'c1',
                field: 'status',
                fieldLabel: 'Status',
                operator: LxFilterOperator.equals,
                value: 'Active',
              ),
            ],
            onChanged: (next) => latest = next,
          ),
        ),
      );
      expect(find.byType(InputChip), findsOneWidget);
      expect(find.text('Status is Active'), findsOneWidget);

      expect(find.byTooltip('Remove filter'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove filter'));
      await tester.pump();
      expect(latest, isEmpty);
    });
  });

  group('LxFilterFacet', () {
    testWidgets('toggles values and reports selection changes', (tester) async {
      var selected = <String>{};
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => LxFilterFacet(
              label: 'Status',
              values: const <String>['Active', 'Paused'],
              selected: selected,
              onChanged: (next) => setState(() => selected = next),
            ),
          ),
        ),
      );
      expect(find.text('Status'), findsOneWidget);
      await tester.tap(find.text('Active'));
      await tester.pump();
      expect(selected, {'Active'});
    });

    testWidgets('search filters the visible values', (tester) async {
      await tester.pumpWidget(
        _host(
          const LxFilterFacet(
            label: 'Status',
            values: <String>['Active', 'Paused'],
            selected: <String>{},
            onChanged: _ignore,
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'pau');
      await tester.pump();
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('Active'), findsNothing);
    });
  });

  group('LxTimelineEditor', () {
    const tracks = <LxTimelineTrack>[
      LxTimelineTrack(
        id: 'video',
        label: 'Video',
        clips: <LxTimelineClip>[
          LxTimelineClip(id: 'v1', start: 0, duration: 10, label: 'Intro'),
        ],
      ),
    ];

    test('clip exposes computed end and copies overrides', () {
      const clip = LxTimelineClip(
        id: 'c1',
        start: 2,
        duration: 5,
        label: 'Clip',
      );
      expect(clip.end, 7);
      final moved = clip.copyWith(start: 4);
      expect(moved.start, 4);
      expect(moved.end, 9);
      expect(moved.id, 'c1');
    });

    testWidgets('renders tracks, clips and reports seek on ruler tap', (
      tester,
    ) async {
      final seeks = <double>[];
      await tester.pumpWidget(
        _host(
          SizedBox(
            height: 200,
            child: LxTimelineEditor(
              tracks: tracks,
              duration: 60,
              onChanged: (_) {},
              onSeek: seeks.add,
            ),
          ),
        ),
      );
      expect(find.text('Video'), findsOneWidget);
      expect(find.text('Intro'), findsOneWidget);

      // Tap the time ruler around the 10 second mark (label offset 96 +
      // 10s * 24px). The first horizontal GestureDetector is the ruler.
      final ruler = find
          .descendant(
            of: find.byType(LxTimelineEditor),
            matching: find.byType(GestureDetector),
          )
          .first;
      final rect = tester.getRect(ruler);
      await tester.tapAt(Offset(rect.left + 96 + 10 * 24, rect.center.dy));
      await tester.pump();
      expect(seeks, isNotEmpty);
      expect(seeks.last, closeTo(10, 1.5));
    });
  });

  group('LxFileManager', () {
    // Built through a helper so dates are not folded to a constant default by
    // the avoid_redundant_argument_values lint.
    DateTime stamp(int day) => DateTime.utc(2026, 12, day);
    final entries = <LxFileEntry>[
      LxFileEntry(name: 'Reports', isFolder: true, modified: stamp(1)),
      LxFileEntry(
        name: 'invoice.pdf',
        isFolder: false,
        sizeBytes: 1536,
        modified: stamp(2),
      ),
    ];

    test('formats byte sizes across units', () {
      expect(lxFormatBytes(null), '—');
      expect(lxFormatBytes(512), '512 B');
      expect(lxFormatBytes(1536), '1.5 KB');
      expect(lxFormatBytes(1024 * 1024 * 3), '3.0 MB');
    });

    testWidgets('shows breadcrumbs, search, rows and opens folders', (
      tester,
    ) async {
      LxFileEntry? opened;
      final queries = <String>[];
      await tester.pumpWidget(
        _host(
          LxFileManager(
            entries: entries,
            path: const <LxFilePathSegment>[
              LxFilePathSegment(id: 'root', label: 'Home'),
              LxFilePathSegment(id: 'docs', label: 'Documents'),
            ],
            onOpenFolder: (entry) => opened = entry,
            onSearchChanged: queries.add,
          ),
        ),
      );
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Documents'), findsOneWidget);
      expect(find.text('Reports'), findsOneWidget);
      expect(find.text('invoice.pdf'), findsOneWidget);
      expect(find.text('1.5 KB'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'inv');
      expect(queries, ['inv']);

      await tester.tap(find.text('Reports'));
      expect(opened?.name, 'Reports');
    });

    testWidgets('empty and loading states render correctly', (tester) async {
      await tester.pumpWidget(
        _host(
          const LxFileManager(
            entries: <LxFileEntry>[],
            path: <LxFilePathSegment>[
              LxFilePathSegment(id: 'root', label: 'Home'),
            ],
          ),
        ),
      );
      expect(find.text('This folder is empty'), findsOneWidget);

      await tester.pumpWidget(
        _host(
          const LxFileManager(
            entries: <LxFileEntry>[],
            path: <LxFilePathSegment>[
              LxFilePathSegment(id: 'root', label: 'Home'),
            ],
            isLoading: true,
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('selecting a file reports the updated selection', (
      tester,
    ) async {
      var selected = <String>{};
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => LxFileManager(
              entries: entries,
              path: const <LxFilePathSegment>[
                LxFilePathSegment(id: 'root', label: 'Home'),
              ],
              selected: selected,
              onSelect: (next) => setState(() => selected = next),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(Checkbox).last);
      await tester.pump();
      expect(selected, {'invoice.pdf'});
    });
  });

  group('LxLocationPicker', () {
    const cairo = LxGeoPoint(
      latitude: 30.0444,
      longitude: 31.2357,
      label: 'Cairo',
      address: 'Egypt',
    );
    const alexandria = LxGeoPoint(
      latitude: 31.2001,
      longitude: 29.9187,
      label: 'Alexandria',
      address: 'Egypt',
    );

    test('haversine distance matches known reference', () {
      // Cairo to Alexandria is roughly 180 km.
      final meters = lxDistanceMeters(cairo, alexandria);
      expect(meters, greaterThan(160000));
      expect(meters, lessThan(200000));
      expect(lxDistanceMeters(cairo, cairo), 0);
    });

    test('geofence contains points within radius', () {
      const fence = LxGeofence(
        id: 'greater-cairo',
        center: cairo,
        radiusMeters: 25000,
        label: 'Greater Cairo',
      );
      expect(fence.contains(cairo), isTrue);
      expect(fence.contains(alexandria), isFalse);
    });

    testWidgets('searches suggestions, selects a point and confirms', (
      tester,
    ) async {
      final selected = <LxGeoPoint>[];
      await tester.pumpWidget(
        _host(
          LxLocationPicker(
            initialPoint: cairo,
            suggestions: const <LxGeoPoint>[cairo, alexandria],
            geofences: const <LxGeofence>[
              LxGeofence(
                id: 'cairo',
                center: cairo,
                radiusMeters: 20000,
                label: 'Cairo zone',
              ),
            ],
            onSelected: selected.add,
          ),
        ),
      );
      expect(find.text('Choose location'), findsOneWidget);
      expect(find.text('Cairo zone'), findsOneWidget);
      expect(find.textContaining('30.04440'), findsOneWidget);

      await tester.tap(find.text('Alexandria'));
      await tester.pump();
      expect(selected.last.label, 'Alexandria');
      expect(find.textContaining('31.20010'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'alex');
      await tester.pump();
      expect(find.text('Cairo'), findsNothing);
      expect(find.text('Alexandria'), findsWidgets);

      await tester.tap(find.text('Confirm location'));
      await tester.pump();
      expect(selected.last.label, 'Alexandria');
    });

    testWidgets('uses custom map preview builder when provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          LxLocationPicker(
            suggestions: const <LxGeoPoint>[cairo],
            mapPreviewBuilder: (context) =>
                const Center(child: Text('Custom map')),
            onSelected: (_) {},
          ),
        ),
      );
      expect(find.text('Custom map'), findsOneWidget);
      expect(find.text('Select a location'), findsNothing);
    });
  });

  group('LxWorkflowBuilder', () {
    const nodes = <LxWorkflowNode>[
      LxWorkflowNode(
        id: 'trigger',
        title: 'Order placed',
        kind: LxWorkflowNodeKind.trigger,
        x: 20,
        y: 20,
      ),
      LxWorkflowNode(
        id: 'approve',
        title: 'Approve',
        kind: LxWorkflowNodeKind.approval,
        x: 300,
        y: 20,
        tone: LxWorkflowTone.warning,
      ),
    ];
    const edges = <LxWorkflowEdge>[
      LxWorkflowEdge(fromId: 'trigger', toId: 'approve', label: 'next'),
    ];

    test('node copyWith preserves identity and overrides fields', () {
      final moved = nodes.first.copyWith(x: 120, badge: '3 steps');
      expect(moved.id, 'trigger');
      expect(moved.kind, LxWorkflowNodeKind.trigger);
      expect(moved.x, 120);
      expect(moved.badge, '3 steps');
      expect(moved.y, 20);
    });

    testWidgets('renders nodes and empty state', (tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            height: 520,
            child: LxWorkflowBuilder(
              nodes: nodes,
              edges: edges,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      expect(find.text('Workflow'), findsOneWidget);
      expect(find.text('Order placed'), findsOneWidget);
      expect(find.text('Approve'), findsOneWidget);

      await tester.pumpWidget(
        _host(
          LxWorkflowBuilder(nodes: const <LxWorkflowNode>[], onChanged: (_) {}),
        ),
      );
      expect(find.text('No steps yet. Add a node to begin.'), findsOneWidget);
    });

    testWidgets('add node appends a new step and tap reports selection', (
      tester,
    ) async {
      var latest = nodes;
      LxWorkflowNode? tapped;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => SizedBox(
              height: 520,
              child: LxWorkflowBuilder(
                nodes: latest,
                edges: edges,
                onChanged: (next) => setState(() => latest = next),
                onNodeTap: (node) => tapped = node,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Add node'));
      await tester.pump();
      expect(latest.length, 3);
      expect(latest.last.title, 'New step');
      expect(latest.last.kind, LxWorkflowNodeKind.action);

      await tester.tap(find.text('Order placed'));
      await tester.pump();
      expect(tapped?.id, 'trigger');
    });

    testWidgets('tapping two nodes connects them with an edge', (tester) async {
      var latestEdges = edges;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => SizedBox(
              height: 520,
              child: LxWorkflowBuilder(
                nodes: nodes,
                edges: latestEdges,
                onChanged: (_) {},
                onEdgeChanged: (next) => setState(() => latestEdges = next),
              ),
            ),
          ),
        ),
      );
      // First tap starts a connection, second completes it.
      await tester.tap(find.text('Approve'));
      await tester.pump();
      await tester.tap(find.text('Order placed'));
      await tester.pump();
      expect(latestEdges.length, 2);
      expect(
        latestEdges.any(
          (edge) => edge.fromId == 'approve' && edge.toId == 'trigger',
        ),
        isTrue,
      );
    });

    testWidgets('delete removes selected node and its edges', (tester) async {
      var latestNodes = nodes;
      var latestEdges = edges;
      LxWorkflowNode? deleted;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => SizedBox(
              height: 520,
              child: LxWorkflowBuilder(
                nodes: latestNodes,
                edges: latestEdges,
                onChanged: (next) => setState(() => latestNodes = next),
                onEdgeChanged: (next) => setState(() => latestEdges = next),
                onNodeDelete: (node) => deleted = node,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Approve'));
      await tester.pump();
      await tester.tap(find.byTooltip('Delete selected'));
      await tester.pump();
      expect(latestNodes.length, 1);
      expect(latestNodes.single.id, 'trigger');
      expect(latestEdges, isEmpty);
      expect(deleted?.id, 'approve');
    });

    testWidgets('zoom controls change the displayed scale percentage', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            height: 520,
            child: LxWorkflowBuilder(
              nodes: nodes,
              edges: edges,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      expect(find.text('100%'), findsOneWidget);
      await tester.tap(find.byTooltip('Zoom in'));
      await tester.pump();
      expect(find.text('100%'), findsNothing);
    });
  });
}
