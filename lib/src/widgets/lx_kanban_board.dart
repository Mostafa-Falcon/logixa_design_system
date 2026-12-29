import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// A task card displayed inside an [LxKanbanBoard] column.
@immutable
class LxKanbanCardData {
  const LxKanbanCardData({
    required this.id,
    required this.title,
    this.description,
    this.assignee,
    this.dueLabel,
    this.color,
    this.tags = const <String>[],
  });

  final String id;
  final String title;
  final String? description;
  final String? assignee;
  final String? dueLabel;
  final Color? color;
  final List<String> tags;
}

/// A workflow lane for [LxKanbanBoard].
@immutable
class LxKanbanColumnData {
  const LxKanbanColumnData({
    required this.id,
    required this.title,
    required this.cards,
    this.color,
  });

  final String id;
  final String title;
  final List<LxKanbanCardData> cards;
  final Color? color;
}

/// Responsive, horizontally-scrollable Kanban board with drag-and-drop.
///
/// The widget does not mutate the supplied columns. Handle [onCardMoved] in
/// the parent, update your state, then pass the updated columns back in.
class LxKanbanBoard extends StatelessWidget {
  const LxKanbanBoard({
    super.key,
    required this.columns,
    required this.onCardMoved,
    this.onCardTap,
    this.columnWidth = 288,
    this.cardBuilder,
    this.emptyLabel = 'اسحب بطاقة إلى هنا',
  });

  final List<LxKanbanColumnData> columns;
  final void Function(String cardId, String fromColumnId, String toColumnId)
  onCardMoved;
  final ValueChanged<LxKanbanCardData>? onCardTap;
  final double columnWidth;
  final Widget Function(BuildContext, LxKanbanCardData)? cardBuilder;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return SizedBox(
      height: 520,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        itemCount: columns.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final column = columns[index];
          final accent = column.color ?? palette.primary;
          return DragTarget<LxKanbanCardData>(
            onWillAcceptWithDetails: (details) =>
                !column.cards.any((card) => card.id == details.data.id),
            onAcceptWithDetails: (details) {
              final source = columns.firstWhere(
                (lane) => lane.cards.any((card) => card.id == details.data.id),
                orElse: () => column,
              );
              if (source.id != column.id) {
                onCardMoved(details.data.id, source.id, column.id);
              }
            },
            builder: (context, candidates, rejected) {
              final hovering = candidates.isNotEmpty;
              return AnimatedContainer(
                duration: context.lxMotionDuration(tokens.motionDuration),
                width: columnWidth,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: hovering
                      ? accent.withValues(alpha: 0.08)
                      : palette.surface.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(tokens.radius),
                  border: Border.all(
                    color: hovering ? accent : palette.border,
                    width: hovering ? 1.6 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            column.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.label,
                          ),
                        ),
                        Text('${column.cards.length}', style: tokens.caption),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: column.cards.isEmpty
                          ? Center(
                              child: Text(emptyLabel, style: tokens.caption),
                            )
                          : ListView.separated(
                              itemCount: column.cards.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, cardIndex) {
                                final card = column.cards[cardIndex];
                                final content =
                                    cardBuilder?.call(context, card) ??
                                    _KanbanCard(
                                      card: card,
                                      accent: accent,
                                      onTap: onCardTap == null
                                          ? null
                                          : () => onCardTap!(card),
                                    );
                                return LongPressDraggable<LxKanbanCardData>(
                                  data: card,
                                  feedback: Material(
                                    color: Colors.transparent,
                                    child: SizedBox(
                                      width: columnWidth - 24,
                                      child: Opacity(
                                        opacity: 0.92,
                                        child: content,
                                      ),
                                    ),
                                  ),
                                  childWhenDragging: Opacity(
                                    opacity: 0.28,
                                    child: content,
                                  ),
                                  child: content,
                                );
                              },
                            ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _KanbanCard extends StatelessWidget {
  const _KanbanCard({required this.card, required this.accent, this.onTap});

  final LxKanbanCardData card;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return Material(
      color: palette.effectiveSurfaceElevated,
      borderRadius: BorderRadius.circular(tokens.radius - 4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radius - 4),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(tokens.radius - 4),
            border: Border.all(color: palette.border),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(width: 3, color: card.color ?? accent),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(card.title, style: tokens.label),
                        if (card.description != null) ...<Widget>[
                          const SizedBox(height: 5),
                          Text(
                            card.description!,
                            style: tokens.caption,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        if (card.tags.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 9),
                          Wrap(
                            spacing: 5,
                            runSpacing: 5,
                            children: card.tags
                                .map(
                                  (tag) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      tag,
                                      style: tokens.caption.copyWith(
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                        if (card.assignee != null ||
                            card.dueLabel != null) ...<Widget>[
                          const SizedBox(height: 10),
                          Row(
                            children: <Widget>[
                              if (card.assignee != null)
                                Expanded(
                                  child: Text(
                                    card.assignee!,
                                    style: tokens.caption,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              if (card.dueLabel != null)
                                Text(card.dueLabel!, style: tokens.caption),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
