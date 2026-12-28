import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Entry in [LxFileManager].
@immutable
class LxFileEntry {
  const LxFileEntry({
    required this.name,
    required this.isFolder,
    this.sizeBytes,
    this.modified,
    this.childCount,
    this.mimeType,
  });

  final String name;
  final bool isFolder;
  final int? sizeBytes;
  final DateTime? modified;

  /// Number of items inside a folder, when known.
  final int? childCount;
  final String? mimeType;
}

/// Breadcrumb segment in the file manager path.
@immutable
class LxFilePathSegment {
  const LxFilePathSegment({required this.id, required this.label});

  final String id;
  final String label;
}

/// Formatted byte size helper, e.g. `1.4 MB`.
String lxFormatBytes(int? bytes) {
  if (bytes == null) return '—';
  const units = <String>['B', 'KB', 'MB', 'GB', 'TB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final text = value >= 10 || unit == 0
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
  return '$text ${units[unit]}';
}

/// File browser with breadcrumb navigation, search, selection and a
/// responsive list (mobile) / table (desktop) layout.
///
/// The widget is presentation-only: the host supplies the current folder's
/// entries and handles navigation and actions.
class LxFileManager extends StatelessWidget {
  const LxFileManager({
    super.key,
    required this.entries,
    required this.path,
    this.onOpenFolder,
    this.onNavigatePath,
    this.onSelect,
    this.selected = const <String>{},
    this.onSearchChanged,
    this.onDelete,
    this.onDownload,
    this.isLoading = false,
    this.emptyLabel = 'This folder is empty',
    this.searchHint = 'Search files...',
  });

  final List<LxFileEntry> entries;
  final List<LxFilePathSegment> path;
  final ValueChanged<LxFileEntry>? onOpenFolder;
  final ValueChanged<LxFilePathSegment>? onNavigatePath;
  final ValueChanged<Set<String>>? onSelect;
  final Set<String> selected;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<LxFileEntry>? onDelete;
  final ValueChanged<LxFileEntry>? onDownload;
  final bool isLoading;
  final String emptyLabel;
  final String searchHint;

  IconData _iconFor(LxFileEntry entry) {
    if (entry.isFolder) return Icons.folder_rounded;
    final name = entry.name.toLowerCase();
    if (name.endsWith('.pdf')) return Icons.picture_as_pdf_rounded;
    if (name.endsWith('.png') ||
        name.endsWith('.jpg') ||
        name.endsWith('.jpeg') ||
        name.endsWith('.webp') ||
        name.endsWith('.gif')) {
      return Icons.image_rounded;
    }
    if (name.endsWith('.zip') || name.endsWith('.rar')) {
      return Icons.folder_zip_rounded;
    }
    if (name.endsWith('.mp4') || name.endsWith('.mov')) {
      return Icons.movie_rounded;
    }
    if (name.endsWith('.mp3') || name.endsWith('.wav')) {
      return Icons.audio_file_rounded;
    }
    return Icons.description_rounded;
  }

  void _toggle(LxFileEntry entry) {
    final next = <String>{...selected};
    if (next.contains(entry.name)) {
      next.remove(entry.name);
    } else {
      next.add(entry.name);
    }
    onSelect?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Path + search
        Row(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    for (var i = 0; i < path.length; i++) ...<Widget>[
                      if (i > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: palette.textMuted,
                          ),
                        ),
                      InkWell(
                        onTap: onNavigatePath == null
                            ? null
                            : () => onNavigatePath!(path[i]),
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Text(
                            path[i].label,
                            style: tokens.caption.copyWith(
                              fontWeight: i == path.length - 1
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: i == path.length - 1
                                  ? palette.textPrimary
                                  : palette.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (onSearchChanged != null)
              SizedBox(
                width: 200,
                child: TextField(
                  decoration: InputDecoration(
                    hintText: searchHint,
                    isDense: true,
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                  ),
                  onChanged: onSearchChanged,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (isLoading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              emptyLabel,
              textAlign: TextAlign.center,
              style: tokens.caption,
            ),
          )
        else
          for (final entry in entries)
            _FileRow(
              entry: entry,
              icon: _iconFor(entry),
              selected: selected.contains(entry.name),
              onTap: () {
                if (entry.isFolder) {
                  onOpenFolder?.call(entry);
                } else {
                  _toggle(entry);
                }
              },
              onToggle: onSelect == null ? null : () => _toggle(entry),
              onDownload: onDownload == null ? null : () => onDownload!(entry),
              onDelete: onDelete == null ? null : () => onDelete!(entry),
            ),
      ],
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.entry,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.onToggle,
    this.onDownload,
    this.onDelete,
  });

  final LxFileEntry entry;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onToggle;
  final VoidCallback? onDownload;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final iconColor = entry.isFolder
        ? palette.warning
        : (selected ? palette.primary : palette.textSecondary);

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radius - 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? palette.primary.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(tokens.radius - 6),
          ),
          child: Row(
            children: <Widget>[
              if (onToggle != null)
                Checkbox(value: selected, onChanged: (_) => onToggle!())
              else
                const SizedBox(width: 4),
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  entry.name,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.label.copyWith(color: palette.textPrimary),
                ),
              ),
              if (entry.isFolder && entry.childCount != null) ...<Widget>[
                Text('${entry.childCount} items', style: tokens.caption),
                const SizedBox(width: 10),
              ] else if (!entry.isFolder) ...<Widget>[
                Text(lxFormatBytes(entry.sizeBytes), style: tokens.caption),
                const SizedBox(width: 10),
              ],
              if (entry.modified != null)
                Text(
                  '${entry.modified!.year}-'
                  '${entry.modified!.month.toString().padLeft(2, '0')}-'
                  '${entry.modified!.day.toString().padLeft(2, '0')}',
                  style: tokens.caption,
                ),
              if (onDownload != null && !entry.isFolder)
                IconButton(
                  tooltip: 'Download',
                  onPressed: onDownload,
                  icon: const Icon(Icons.download_rounded, size: 18),
                ),
              if (onDelete != null)
                IconButton(
                  tooltip: 'Delete',
                  onPressed: onDelete,
                  color: palette.danger,
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
