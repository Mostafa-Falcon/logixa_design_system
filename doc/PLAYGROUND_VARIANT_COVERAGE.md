# Playground Preview and Variant Coverage

## Dedicated live previews

The current Playground contains 26 dedicated live previews: Button, Card, Input, Switch, Badge, Checkbox, Segmented Control, Progress Bar, Status Chip, Avatar, Stat Card, Empty State, Skeleton, Info Row, Date Picker, Dropdown, Radio Group, Tabs, Pagination, Breadcrumbs, Search Bar, Error State, Form Section, Page Header, Onboarding Carousel and Two-Factor Panel.

The catalog contains 132 records. The remaining 106 records are not yet represented by dedicated live preview builders. Some records are foundation types or grouped modules and should be covered by family-level examples rather than a misleading one-record/one-widget rule.

## Variant/state gallery coverage

| Component | Gallery coverage |
|---|---|
| Button | All declared variants, all size presets, loading and disabled |
| Card | All declared surface styles |
| Input | All declared visual variants and validation states |
| Avatar | Four representative sizes and online indicator |
| Status Chip | All declared semantic tones |
| Checkbox | Checked, unchecked and disabled |
| Switch | On and off |
| Badge | Empty, regular and capped-count examples |
| Progress | Partial, in-progress and complete |
| Segmented Control | Each selectable option selected in turn |
| Tabs | First, middle and last selected indices |
| Pagination | First, middle and last pages |
| Radio Group | Each billing-cycle option selected in turn |

This is the current implemented gallery inventory. It does not claim exhaustive state coverage for every catalog record. New gallery branches should be added alongside each new live preview and should exercise every public enum value plus loading, disabled, error, focus and selected states where those concepts apply.

## 0.17.0-dev.9 / workspace 0.18.0-dev.8 additions

The variant gallery now also demonstrates selected-state permutations for Segmented Control and Tabs, first/middle/last Pagination states, and both billing-cycle selections for Radio Group. These are representative state galleries; they do not replace keyboard, focus, screen-reader or full responsive interaction testing. The example app's visible version labels are aligned to the Flutter package version `0.17.0`.


## Accessibility semantics follow-up (0.17.0-dev.10)

Checkbox and tab semantics regression tests were added, and checkbox, switch, radio, segmented-control and tab widgets now expose explicit state and accessibility activation semantics. These changes do not increase the dedicated preview count and do not close the broader keyboard/focus/contrast/touch-target audit.


## 0.17.0-dev.15 update

The Playground now ships 26 dedicated previews (adding Onboarding Carousel and Two-Factor Panel) and the shared catalog holds 132 entries, including the 0.17.0 domain modules. This still does not claim full golden, keyboard or screen-reader coverage.
