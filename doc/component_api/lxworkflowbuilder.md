# LxWorkflowBuilder

**Category:** Project & Workflow  
**Description:** Visual workflow canvas with draggable nodes, curved edges, pan, zoom and connect actions.  
**Source:** `lib/src/widgets/lx_workflow_builder.dart`  

## Usage

```dart
LxWorkflowBuilder(nodes: nodes, edges: edges, onChanged: onChanged, onEdgeChanged: onEdges)
```

## Public constructor declarations (source extracts)

### `LxWorkflowBuilder`

```dart
const LxWorkflowBuilder({
    super.key,
    required this.nodes,
    required this.onChanged,
    this.edges = const <LxWorkflowEdge>[],
    this.onEdgeChanged,
    this.onNodeTap,
    this.onNodeDelete,
    this.onEdgeTap,
    this.nodeWidth = 200,
    this.nodeHeight = 68,
    this.canvasMinWidth = 900,
    this.canvasMinHeight = 560,
    this.title = 'Workflow',
    this.emptyLabel = 'No steps yet. Add a node to begin.',
    this.copySuffix = ' (copy)',
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_workflow_builder.dart`](../../lib/src/widgets/lx_workflow_builder.dart)
