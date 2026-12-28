# Accessibility Coverage Matrix

This matrix separates implemented semantics from executed evidence. A semantics implementation or an authored test is not a platform-conformance result.

| Control family | Current semantics / interaction support | Regression evidence in repository | Still required |
|---|---|---|---|
| `LxButton` | Button role, label and enabled state | Existing widget tests; re-audit exact disabled/loading combinations | Keyboard activation, focus order/indicator, screen-reader verification, target size |
| `LxCheckbox` | Checked/mixed state, enabled state and tap action | New checked + mixed semantics widget test (not yet run) | Label composition in tiles, keyboard focus/activation, platform verification |
| `LxSwitch` | Toggled state, enabled state and tap action | Existing component tests need semantics assertions | Keyboard/focus behavior and screen-reader verification |
| `LxRadioGroup` | Mutually-exclusive checked/selected state, option label and tap action | No dedicated semantics regression test yet | Arrow-key navigation, group labeling/focus, screen-reader verification |
| `LxSegmentedControl` | Button role, option label, selected state and tap action | Gallery state coverage only | Keyboard navigation, focus behavior and semantics regression tests |
| `LxTabs` | Button role, tab label/badge, selected state and tap action | New semantics widget test (not yet run) | Arrow-key navigation, tablist/tab roles, associated panel semantics |
| `LxDropdown` | Existing keyboard activation and option exposure | Keyboard activation widget test | Full arrow/home/end/escape matrix, selected/disabled announcements |
| `LxMultiSelectDropdown` | Existing keyboard activation and option exposure | Space activation widget test | Full keyboard matrix, checked announcements and focus restoration |
| `LxPopover` | Trigger interaction and focus restoration | Focus restoration widget test | Escape behavior, tab trapping policy per use case, screen-reader announcements |
| `LxPagination` | Direction-aware previous/next controls and page clamping | Existing bounds and LTR ordering tests | Button labels, disabled boundaries, keyboard and RTL matrix |
| Other interactive families | Varies by widget; not audited exhaustively | Scattered component tests | Inventory every family and audit semantics, focus, keyboard, contrast and target size |

## Required closure evidence

- Run all Flutter tests and formatter/analyzer checks on Flutter 3.47.0 and 3.50.0.
- Add a reusable semantics test helper and assertions for every interactive family, including disabled and loading states.
- Verify keyboard activation, navigation, Escape behavior, focus order, focus restoration and visible focus indicators on desktop/web.
- Verify TalkBack, VoiceOver and web screen-reader output on real supported platforms; widget tests alone cannot establish this.
- Measure minimum touch targets and contrast for default, hover, focus, selected, disabled, error and high-contrast states.
- Repeat directional checks in RTL and LTR, including Arabic labels and mixed-direction content.

## Status

The 0.17.0-dev.10 work closes a specific semantics gap for checkbox, switch, radio, segmented-control and tab state/action exposure. It does **not** close the full accessibility gate.
