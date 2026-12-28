import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Semantic tone for timeline and activity entries.
enum LxTimelineTone { neutral, primary, success, warning, danger, info }

Color _resolveTone(LxTokens tokens, LxTimelineTone tone) => switch (tone) {
  LxTimelineTone.neutral => tokens.palette.textSecondary,
  LxTimelineTone.primary => tokens.palette.primary,
  LxTimelineTone.success => tokens.palette.success,
  LxTimelineTone.warning => tokens.palette.warning,
  LxTimelineTone.danger => tokens.palette.danger,
  LxTimelineTone.info => tokens.palette.effectiveInfo,
};

IconData _resolveIcon(LxTimelineTone tone) => switch (tone) {
  LxTimelineTone.neutral => Icons.radio_button_unchecked_rounded,
  LxTimelineTone.primary => Icons.bolt_rounded,
  LxTimelineTone.success => Icons.check_circle_outline_rounded,
  LxTimelineTone.warning => Icons.warning_amber_rounded,
  LxTimelineTone.danger => Icons.error_outline_rounded,
  LxTimelineTone.info => Icons.info_outline_rounded,
};

/// Immutable model for an audit or change-history entry.
@immutable
class LxAuditEntry {
  const LxAuditEntry({
    required this.id,
    required this.title,
    required this.timestamp,
    this.description,
    this.actor,
    this.tone = LxTimelineTone.neutral,
    this.icon,
  });

  final String id;
  final String title;
  final DateTime timestamp;
  final String? description;
  final String? actor;
  final LxTimelineTone tone;
  final IconData? icon;
}

/// Vertical, chronological audit trail with a continuous connector line.
///
/// Entries are rendered in the order supplied. Pass [reverse] to display the
/// newest entry first while keeping the connector continuous. The timeline is
/// purely presentational and works identically in RTL and LTR layouts.
class LxAuditTimeline extends StatelessWidget {
  const LxAuditTimeline({
    super.key,
    required this.entries,
    this.showConnector = true,
    this.reverse = false,
    this.semanticLabel,
  });

  final List<LxAuditEntry> entries;
  final bool showConnector;
  final bool reverse;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final ordered = reverse
        ? entries.reversed.toList(growable: false)
        : entries;
    if (ordered.isEmpty) return const SizedBox.shrink();

    return Semantics(
      label: semanticLabel ?? 'Audit timeline',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var index = 0; index < ordered.length; index++)
            _AuditRow(
              entry: ordered[index],
              isFirst: index == 0,
              isLast: index == ordered.length - 1,
              showConnector: showConnector,
              tokens: tokens,
              lineColor: palette.border,
            ),
        ],
      ),
    );
  }
}

class _AuditRow extends StatelessWidget {
  const _AuditRow({
    required this.entry,
    required this.isFirst,
    required this.isLast,
    required this.showConnector,
    required this.tokens,
    required this.lineColor,
  });

  final LxAuditEntry entry;
  final bool isFirst;
  final bool isLast;
  final bool showConnector;
  final LxTokens tokens;
  final Color lineColor;

  @override
  Widget build(BuildContext context) {
    final tone = _resolveTone(tokens, entry.tone);
    final palette = tokens.palette;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 28,
            child: Column(
              children: <Widget>[
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(top: 5),
                  decoration: BoxDecoration(
                    color: tone.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                    border: Border.all(color: tone, width: 2),
                  ),
                ),
                if (showConnector && !isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      color: lineColor.withValues(alpha: 0.6),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        entry.icon ?? _resolveIcon(entry.tone),
                        size: 16,
                        color: tone,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          entry.title,
                          style: tokens.label.copyWith(
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatTimestamp(context, entry.timestamp),
                        style: tokens.caption.copyWith(
                          color: palette.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  if (entry.description != null) ...<Widget>[
                    const SizedBox(height: 3),
                    Text(
                      entry.description!,
                      style: tokens.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                  if (entry.actor != null) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      entry.actor!,
                      style: tokens.caption.copyWith(
                        color: palette.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Uses the Material localizations when available and falls back to an
  /// ISO-like format otherwise so the widget stays usable without a context
  /// that provides `MaterialLocalizations`.
  static String _formatTimestamp(BuildContext context, DateTime value) {
    final local = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    );
    if (local != null) {
      return '${local.formatShortDate(value)} · ${local.formatTimeOfDay(TimeOfDay.fromDateTime(value))}';
    }
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '${value.year}-$month-$day $hour:$minute';
  }
}

/// A single entry in an [LxActivityFeed].
@immutable
class LxActivityItem {
  const LxActivityItem({
    required this.id,
    required this.actor,
    required this.action,
    required this.timestamp,
    this.target,
    this.avatarLabel,
    this.tone = LxTimelineTone.primary,
  });

  final String id;
  final String actor;
  final String action;
  final DateTime timestamp;
  final String? target;
  final String? avatarLabel;
  final LxTimelineTone tone;
}

/// Compact, scrollable feed of recent activity such as comments, updates and
/// system events. Each row pairs a tone-colored avatar with a sentence-style
/// summary and a muted timestamp.
class LxActivityFeed extends StatelessWidget {
  const LxActivityFeed({
    super.key,
    required this.items,
    this.maxHeight,
    this.shrinkWrap = true,
    this.avatarSize = 32,
  });

  final List<LxActivityItem> items;

  /// Caps the feed height with a scrollable list when set.
  final double? maxHeight;
  final bool shrinkWrap;
  final double avatarSize;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    // A single list implementation keeps shrink-wrap and scrolling behavior
    // predictable in both fixed-height and unbounded parent layouts.
    final list = ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap
          ? const NeverScrollableScrollPhysics()
          : const ClampingScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (context, index) => Divider(
        height: 16,
        color: tokens.palette.border.withValues(alpha: 0.5),
      ),
      itemBuilder: (BuildContext context, int index) =>
          _ActivityRow(item: items[index], avatarSize: avatarSize),
    );
    if (maxHeight == null) return list;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight!),
      child: list,
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.item, required this.avatarSize});

  final LxActivityItem item;
  final double avatarSize;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final tone = _resolveTone(tokens, item.tone);
    final initials = (item.avatarLabel ?? item.actor)
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .take(2)
        .map((String part) => part.characters.first.toUpperCase())
        .join();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: avatarSize,
          height: avatarSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tone.withValues(alpha: 0.14),
            shape: BoxShape.circle,
            border: Border.all(color: tone.withValues(alpha: 0.4)),
          ),
          child: Text(
            initials,
            style: tokens.caption.copyWith(
              color: tone,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text.rich(
                TextSpan(
                  style: tokens.caption.copyWith(color: palette.textSecondary),
                  children: <InlineSpan>[
                    TextSpan(
                      text: item.actor,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: palette.textPrimary,
                      ),
                    ),
                    TextSpan(text: ' ${item.action}'),
                    if (item.target != null)
                      TextSpan(
                        text: ' ${item.target}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: palette.primary,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _relativeTime(item.timestamp),
                style: tokens.caption.copyWith(
                  color: palette.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _relativeTime(DateTime timestamp) {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
