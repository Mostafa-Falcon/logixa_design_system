import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_checkbox.dart';

/// Comparison operator for a single filter condition.
enum LxFilterOperator {
  equals('is'),
  notEquals('is not'),
  contains('contains'),
  greaterThan('>'),
  greaterThanOrEqual('>='),
  lessThan('<'),
  lessThanOrEqual('<='),
  between('between'),
  isEmpty('is empty'),
  isNotEmpty('is not empty');

  const LxFilterOperator(this.label);

  /// Human-readable operator label.
  final String label;
}

/// One configurable filter condition, e.g. `Status is Active` or
/// `Amount between 100 and 500`.
@immutable
class LxFilterCondition {
  const LxFilterCondition({
    required this.id,
    required this.field,
    required this.fieldLabel,
    required this.operator,
    this.value,
    this.secondValue,
    this.valueOptions,
    this.valueLabel,
  });

  final String id;
  final String field;
  final String fieldLabel;
  final LxFilterOperator operator;
  final String? value;
  final String? secondValue;

  /// Suggested values offered by the condition editor for this field.
  final List<String>? valueOptions;
  final String? valueLabel;

  /// Whether this operator requires a value input.
  bool get needsValue =>
      operator != LxFilterOperator.isEmpty &&
      operator != LxFilterOperator.isNotEmpty;

  /// Whether this operator needs the second bound (for `between`).
  bool get needsSecondValue => operator == LxFilterOperator.between;

  /// Returns a summary label such as `Status is Active`.
  String get summary {
    if (!needsValue) return '$fieldLabel ${operator.label}';
    if (needsSecondValue) {
      return '$fieldLabel ${operator.label} ${value ?? '…'} – '
          '${secondValue ?? '…'}';
    }
    return '$fieldLabel ${operator.label} ${value ?? '…'}';
  }

  LxFilterCondition copyWith({
    LxFilterOperator? operator,
    String? value,
    String? secondValue,
  }) => LxFilterCondition(
    id: id,
    field: field,
    fieldLabel: fieldLabel,
    operator: operator ?? this.operator,
    value: value ?? this.value,
    secondValue: secondValue ?? this.secondValue,
    valueOptions: valueOptions,
    valueLabel: valueLabel,
  );
}

/// Definition of a filterable field used by [LxAdvancedFilterBuilder].
@immutable
class LxFilterField {
  const LxFilterField({
    required this.id,
    required this.label,
    this.operators = LxFilterOperator.values,
    this.valueOptions,
    this.valueLabel,
  });

  final String id;
  final String label;
  final List<LxFilterOperator> operators;
  final List<String>? valueOptions;
  final String? valueLabel;
}

/// Stateful filter builder with add/remove conditions, AND logic and a compact
/// summary of active filters. Pass [conditions] and [fields] to render the
/// current state; [onChanged] reports the next list of conditions.
class LxAdvancedFilterBuilder extends StatefulWidget {
  const LxAdvancedFilterBuilder({
    super.key,
    required this.fields,
    required this.conditions,
    required this.onChanged,
    this.onApply,
    this.onClear,
    this.title = 'Filters',
    this.addLabel = 'Add filter',
    this.applyLabel = 'Apply filters',
    this.emptyLabel = 'No filters applied',
  });

  final List<LxFilterField> fields;
  final List<LxFilterCondition> conditions;
  final ValueChanged<List<LxFilterCondition>> onChanged;
  final VoidCallback? onApply;
  final VoidCallback? onClear;
  final String title;
  final String addLabel;
  final String applyLabel;
  final String emptyLabel;

  @override
  State<LxAdvancedFilterBuilder> createState() =>
      _LxAdvancedFilterBuilderState();
}

class _LxAdvancedFilterBuilderState extends State<LxAdvancedFilterBuilder> {
  int _sequence = 0;

  LxFilterCondition _createCondition(LxFilterField field) {
    _sequence++;
    return LxFilterCondition(
      id: 'filter-${DateTime.now().microsecondsSinceEpoch}-$_sequence',
      field: field.id,
      fieldLabel: field.label,
      operator: field.operators.first,
      valueOptions: field.valueOptions,
      valueLabel: field.valueLabel,
    );
  }

  void _replace(LxFilterCondition next) {
    final updated = <LxFilterCondition>[
      for (final condition in widget.conditions)
        if (condition.id == next.id) next else condition,
    ];
    widget.onChanged(updated);
  }

  void _remove(String id) {
    widget.onChanged(
      widget.conditions.where((condition) => condition.id != id).toList(),
    );
  }

  Future<void> _addCondition() async {
    if (widget.fields.isEmpty) return;
    final field = await showDialog<LxFilterField>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Choose a field'),
        children: <Widget>[
          for (final option in widget.fields)
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(option),
              child: Text(option.label),
            ),
        ],
      ),
    );
    if (field == null) return;
    final created = _createCondition(field);
    widget.onChanged(<LxFilterCondition>[...widget.conditions, created]);
  }

  Future<void> _editCondition(LxFilterCondition condition) async {
    final field = widget.fields
        .where((candidate) => candidate.id == condition.field)
        .firstOrNull;
    if (field == null) return;
    var draft = condition;
    final saved = await showDialog<LxFilterCondition>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(condition.fieldLabel),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                DropdownButtonFormField<LxFilterOperator>(
                  initialValue: draft.operator,
                  decoration: const InputDecoration(labelText: 'Operator'),
                  items: <DropdownMenuItem<LxFilterOperator>>[
                    for (final operator in field.operators)
                      DropdownMenuItem(
                        value: operator,
                        child: Text(operator.label),
                      ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setDialogState(
                      () => draft = draft.copyWith(operator: value),
                    );
                  },
                ),
                if (draft.needsValue) ...<Widget>[
                  const SizedBox(height: 12),
                  if (field.valueOptions != null)
                    DropdownButtonFormField<String>(
                      initialValue: field.valueOptions!.contains(draft.value)
                          ? draft.value
                          : null,
                      decoration: InputDecoration(
                        labelText: field.valueLabel ?? 'Value',
                      ),
                      items: <DropdownMenuItem<String>>[
                        for (final option in field.valueOptions!)
                          DropdownMenuItem(value: option, child: Text(option)),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setDialogState(
                          () => draft = draft.copyWith(value: value),
                        );
                      },
                    )
                  else
                    TextFormField(
                      initialValue: draft.value,
                      decoration: InputDecoration(
                        labelText: field.valueLabel ?? 'Value',
                      ),
                      onChanged: (value) {
                        draft = LxFilterCondition(
                          id: draft.id,
                          field: draft.field,
                          fieldLabel: draft.fieldLabel,
                          operator: draft.operator,
                          value: value,
                          secondValue: draft.secondValue,
                          valueOptions: draft.valueOptions,
                          valueLabel: draft.valueLabel,
                        );
                      },
                    ),
                ],
                if (draft.needsSecondValue) ...<Widget>[
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: draft.secondValue,
                    decoration: const InputDecoration(labelText: 'And up to'),
                    onChanged: (value) {
                      draft = LxFilterCondition(
                        id: draft.id,
                        field: draft.field,
                        fieldLabel: draft.fieldLabel,
                        operator: draft.operator,
                        value: draft.value,
                        secondValue: value,
                        valueOptions: draft.valueOptions,
                        valueLabel: draft.valueLabel,
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(draft),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved == null) return;
    _replace(saved);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                widget.title,
                style: tokens.label.copyWith(color: palette.textPrimary),
              ),
            ),
            if (widget.conditions.isNotEmpty)
              Text(
                '${widget.conditions.length} active',
                style: tokens.caption.copyWith(color: palette.primary),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (widget.conditions.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.surfaceSubtle ?? palette.surface,
              borderRadius: BorderRadius.circular(tokens.radius - 6),
              border: Border.all(color: palette.border),
            ),
            child: Text(
              widget.emptyLabel,
              style: tokens.caption,
              textAlign: TextAlign.center,
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final condition in widget.conditions)
                InputChip(
                  label: Text(condition.summary),
                  onPressed: () => _editCondition(condition),
                  onDeleted: () => _remove(condition.id),
                  deleteButtonTooltipMessage: 'Remove filter',
                ),
            ],
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            OutlinedButton.icon(
              onPressed: _addCondition,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(widget.addLabel),
            ),
            if (widget.onClear != null && widget.conditions.isNotEmpty)
              TextButton(
                onPressed: widget.onClear,
                child: const Text('Clear all'),
              ),
            if (widget.onApply != null)
              FilledButton(
                onPressed: widget.onApply,
                child: Text(widget.applyLabel),
              ),
          ],
        ),
      ],
    );
  }
}

/// A checkbox list of selectable values for a single facet, used as a
/// lightweight filter panel beside tables or search results.
class LxFilterFacet extends StatefulWidget {
  const LxFilterFacet({
    super.key,
    required this.label,
    required this.values,
    required this.selected,
    required this.onChanged,
    this.showSearch = true,
    this.searchHint = 'Search...',
  });

  final String label;
  final List<String> values;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final bool showSearch;
  final String searchHint;

  @override
  State<LxFilterFacet> createState() => _LxFilterFacetState();
}

class _LxFilterFacetState extends State<LxFilterFacet> {
  // Search text lives in real state so parent rebuilds never reset the query.
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final query = _query.trim().toLowerCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          widget.label,
          style: tokens.label.copyWith(
            fontWeight: FontWeight.w700,
            color: tokens.palette.textPrimary,
          ),
        ),
        if (widget.showSearch) ...<Widget>[
          const SizedBox(height: 6),
          TextField(
            decoration: InputDecoration(
              hintText: widget.searchHint,
              isDense: true,
              prefixIcon: const Icon(Icons.search_rounded, size: 18),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ],
        const SizedBox(height: 6),
        for (final value in widget.values)
          if (value.toLowerCase().contains(query))
            LxCheckboxListTile(
              value: widget.selected.contains(value),
              title: Text(value),
              dense: true,
              onChanged: (checked) {
                final next = <String>{...widget.selected};
                if (checked ?? false) {
                  next.add(value);
                } else {
                  next.remove(value);
                }
                widget.onChanged(next);
              },
            ),
      ],
    );
  }
}
