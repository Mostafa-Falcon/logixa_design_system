import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

void main() {
  testWidgets('LxKanbanBoard renders lanes, cards and metadata', (
    WidgetTester tester,
  ) async {
    final columns = <LxKanbanColumnData>[
      const LxKanbanColumnData(
        id: 'todo',
        title: 'قيد التنفيذ',
        cards: <LxKanbanCardData>[
          LxKanbanCardData(
            id: 'task-1',
            title: 'تجهيز التصميم',
            description: 'مراجعة الواجهات',
            assignee: 'مصطفى',
            tags: <String>['UI', 'Review'],
          ),
        ],
      ),
      const LxKanbanColumnData(id: 'done', title: 'مكتمل', cards: []),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: LxTheme.build(LxTokens.fallback.copyWith(useGoogleFonts: false)),
        home: Scaffold(
          body: LxKanbanBoard(columns: columns, onCardMoved: (_, _, _) {}),
        ),
      ),
    );

    expect(find.text('قيد التنفيذ'), findsOneWidget);
    expect(find.text('تجهيز التصميم'), findsOneWidget);
    expect(find.text('مصطفى'), findsOneWidget);
    expect(find.text('مكتمل'), findsOneWidget);
  });

  testWidgets('LxTreeView expands branches and reports selection', (
    WidgetTester tester,
  ) async {
    LxTreeNode<String>? selected;
    final nodes = <LxTreeNode<String>>[
      const LxTreeNode<String>(
        id: 'root',
        label: 'المشروع',
        children: <LxTreeNode<String>>[
          LxTreeNode<String>(id: 'child', label: 'المهام', value: 'tasks'),
        ],
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: LxTheme.build(LxTokens.fallback.copyWith(useGoogleFonts: false)),
        home: Scaffold(
          body: LxTreeView<String>(
            nodes: nodes,
            onSelected: (node) => selected = node,
          ),
        ),
      ),
    );

    expect(find.text('المشروع'), findsOneWidget);
    expect(find.text('المهام'), findsNothing);
    await tester.tap(find.text('المشروع'));
    await tester.pumpAndSettle();
    expect(find.text('المهام'), findsOneWidget);
    await tester.tap(find.text('المهام'));
    expect(selected?.value, 'tasks');
  });
}
