// Searchable catalog of the public Logixa component families in example app.
// ignore_for_file: always_use_package_imports

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

import 'component_catalog.dart';

/// Searchable catalog of the public Logixa component families.
/// The explorer is part of the example app; it does not add runtime
/// dependencies or increase the package's production API surface.
class ComponentExplorer extends StatefulWidget {
  const ComponentExplorer({super.key});

  @override
  State<ComponentExplorer> createState() => _ComponentExplorerState();
}

class _ComponentExplorerState extends State<ComponentExplorer> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _category = 'All';

  // Catalog metadata is shared with the playground.

  List<String> get _categories => <String>[
    'All',
    ...(LxComponentCatalog.items.map((item) => item.category).toSet().toList()
      ..sort()),
  ];

  List<LxComponentInfo> get _filtered {
    final normalized = _query.trim().toLowerCase();
    return LxComponentCatalog.items.where((item) {
      final matchesCategory = _category == 'All' || item.category == _category;
      final haystack =
          '${item.name} ${item.category} ${item.description} ${item.file}'
              .toLowerCase();
      return matchesCategory &&
          (normalized.isEmpty || haystack.contains(normalized));
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const LxPageHeader(
          title: 'LX Component Explorer',
          subtitle: 'ابحث في عائلات المكونات واستكشف الاستخدامات والملفات والتصنيفات.',
          badge: '0.17.0',
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: 'Search components, categories or files...',
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final category in _categories)
              ChoiceChip(
                label: Text(category),
                selected: _category == category,
                onSelected: (_) => setState(() => _category = category),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '${items.length} component families',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(() {
                _category = 'All';
                _query = '';
                _searchController.clear();
              }),
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('Reset filters'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          const LxEmptyState(
            title: 'No components found',
            subtitle: 'Try another keyword or clear the selected category.',
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1100
                  ? 3
                  : constraints.maxWidth >= 650
                  ? 2
                  : 1;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 174,
                ),
                itemBuilder: (context, index) => _ComponentTile(
                  item: items[index],
                  onTap: () => _showDetails(context, items[index]),
                ),
              );
            },
          ),
        const SizedBox(height: 16),
        Text(
          'Catalog entries describe public component families. Check each widget source and API docs for the complete constructor contract.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  String _sourceDirectory(LxComponentInfo item) {
    if (item.file == 'lx_responsive.dart') return 'responsive';
    if (item.file == 'lx_foundation_tokens.dart' ||
        item.file == 'lx_palette.dart' ||
        item.file == 'lx_spacing.dart' ||
        item.file == 'lx_theme.dart' ||
        item.file == 'lx_theme_controller.dart' ||
        item.file == 'lx_tokens.dart' ||
        item.file == 'lx_typography.dart') {
      return 'tokens';
    }
    return 'widgets';
  }

  void _showDetails(BuildContext context, LxComponentInfo item) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: <Widget>[
            const Icon(Icons.widgets_outlined),
            const SizedBox(width: 10),
            Expanded(child: Text(item.name)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Chip(label: Text(item.category)),
              const SizedBox(height: 8),
              Text(item.description),
              const SizedBox(height: 16),
              const Text(
                'Source file',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              SelectableText('lib/src/${_sourceDirectory(item)}/${item.file}'),
              const SizedBox(height: 16),
              const Text(
                'Usage starting point',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(dialogContext)
                      .colorScheme
                      .surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SelectableText(
                  "import 'package:logixa_design_system/logixa_design_system.dart';\n\n${item.example};",
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(
                  text: 'lib/src/${_sourceDirectory(item)}/${item.file}',
                ),
              );
              if (!dialogContext.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Source path copied')),
              );
            },
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy source path'),
          ),
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(
                  text:
                      "import 'package:logixa_design_system/logixa_design_system.dart';\n\n${item.example};",
                ),
              );
              if (!dialogContext.mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('API usage copied')));
            },
            icon: const Icon(Icons.code_rounded),
            label: const Text('Copy API usage'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _ComponentTile extends StatelessWidget {
  const _ComponentTile({required this.item, required this.onTap});

  final LxComponentInfo item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${item.name}, ${item.category}',
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: LxCard(
        style: LxSurfaceStyle.soft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  _iconFor(item.category),
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const Icon(Icons.open_in_new_rounded, size: 16),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Text(
                item.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.category,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  IconData _iconFor(String category) => switch (category) {
    'Forms' => Icons.edit_note_rounded,
    'Navigation' => Icons.navigation_rounded,
    'Data & Analytics' => Icons.query_stats_rounded,
    'Feedback' => Icons.notifications_active_outlined,
    'Communication' => Icons.forum_outlined,
    'Files & Capture' => Icons.attach_file_rounded,
    'Maps & Logistics' => Icons.map_outlined,
    'Commerce' => Icons.shopping_bag_outlined,
    'Visual & Motion' => Icons.auto_awesome_rounded,
    'Theming' => Icons.palette_outlined,
    'Foundations' => Icons.foundation_rounded,
    _ => Icons.widgets_outlined,
  };
}
