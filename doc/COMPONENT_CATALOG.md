# Component Catalog & API Index

This index is generated from `example/lib/component_catalog.dart`. It is a navigation aid and usage starting point, not a substitute for the full constructor/API reference.

**Catalog entries:** 142

Full per-entry API reference: [Component API Reference](COMPONENT_API_REFERENCE.md). Audit and source-extraction notes: [Component API Audit](COMPONENT_API_AUDIT.md).

| Component / family | Category | Source | Usage starting point |
|---|---|---|---|
| **LxButton** — Buttons with variants, sizes, icons and loading states. | Actions | `lib/src/widgets/lx_button.dart` | `LxButton(label: 'Save', onPressed: () {})` |
| **LxCard** — Composable content surface with configurable elevation and visual styles. | Surfaces | `lib/src/widgets/lx_card.dart` | `LxCard(child: Text('Content'))` |
| **LxInput** — Text input with labels, hints, validation and visual variants. | Forms | `lib/src/widgets/lx_input.dart` | `LxInput(label: 'Email')` |
| **LxDropdown** — Anchored selection menu for compact option lists. | Forms | `lib/src/widgets/lx_dropdown.dart` | `LxDropdown(...)` |
| **LxAutocompleteField** — Search-assisted text entry with suggestions. | Forms | `lib/src/widgets/lx_autocomplete.dart` | `LxAutocompleteField<T>(...)` |
| **LxCheckbox** — Accessible single and grouped boolean selection. | Forms | `lib/src/widgets/lx_checkbox.dart` | `LxCheckbox(value: value, onChanged: onChanged)` |
| **LxRadioGroup** — Single-choice selection from a defined option set. | Forms | `lib/src/widgets/lx_radio_group.dart` | `LxRadioGroup(...)` |
| **LxSwitch** — Compact adaptive on/off control. | Forms | `lib/src/widgets/lx_toggle.dart` | `LxSwitch(value: enabled, onChanged: onChanged)` |
| **LxSegmentedControl** — Inline mutually exclusive choices. | Forms | `lib/src/widgets/lx_segmented_control.dart` | `LxSegmentedControl(...)` |
| **LxOtpInput** — One-time password and verification code entry. | Forms | `lib/src/widgets/lx_otp_input.dart` | `LxOtpInput(...)` |
| **LxTagInput** — Tokenized multi-value text entry. | Forms | `lib/src/widgets/lx_tag_input.dart` | `LxTagInput(...)` |
| **LxDatePickerField** — Date selection surface for scheduling workflows. | Forms | `lib/src/widgets/lx_date_picker.dart` | `LxDatePickerField(...)` |
| **LxPinPad** — Numeric PIN entry interface. | Forms | `lib/src/widgets/lx_pin_pad.dart` | `LxPinPad(...)` |
| **LxSpecializedInputs** — Purpose-built input controls for common business data. | Forms | `lib/src/widgets/lx_specialized_inputs.dart` | `Specialized input widgets` |
| **LxFormScope** — Shared form state and validation coordination. | Forms | `lib/src/widgets/lx_form_scope.dart` | `LxFormScope(...)` |
| **LxFormSection** — Structured form grouping with headings and descriptions. | Forms | `lib/src/widgets/lx_form_section.dart` | `LxFormSection(...)` |
| **LxShell** — Adaptive application shell for mobile, desktop and web layouts. | Navigation | `lib/src/widgets/lx_shell.dart` | `LxShell(...)` |
| **LxSidebar** — Navigation rail and sidebar patterns. | Navigation | `lib/src/widgets/lx_sidebar.dart` | `LxSidebar(...)` |
| **LxNavbar** — Top navigation and toolbar patterns. | Navigation | `lib/src/widgets/lx_navbar.dart` | `LxNavbar(...)` |
| **LxBottomNavBar** — Mobile bottom navigation. | Navigation | `lib/src/widgets/lx_bottom_nav_bar.dart` | `LxBottomNavBar(...)` |
| **LxTabs** — Tabbed content navigation. | Navigation | `lib/src/widgets/lx_tabs.dart` | `LxTabs(...)` |
| **LxBreadcrumbs** — Hierarchical location navigation. | Navigation | `lib/src/widgets/lx_breadcrumbs.dart` | `LxBreadcrumbs(...)` |
| **LxCommandPalette** — Keyboard-friendly command and page launcher. | Navigation | `lib/src/widgets/lx_command_palette.dart` | `showLxCommandPalette(...)` |
| **LxSearchBar** — Search input surface for app-level discovery. | Navigation | `lib/src/widgets/lx_search_bar.dart` | `LxSearchBar(...)` |
| **LxPageRoute / LxScrollReveal** — Reusable page transitions, scroll-aware entrances and reduced-motion-aware choreography. | Motion & Interaction | `lib/src/widgets/lx_motion_choreography.dart` | `LxPageRoute(builder: (_) => const Page())` |
| **LxKanbanBoard** — Drag-and-drop workflow board with customizable task cards and lanes. | Project & Workflow | `lib/src/widgets/lx_kanban_board.dart` | `LxKanbanBoard(...)` |
| **LxDataTable** — Tabular data presentation with structured columns. | Data & Analytics | `lib/src/widgets/lx_data_table.dart` | `LxDataTable(...)` |
| **LxEnterpriseTable** — Enterprise table interactions and data operations. | Data & Analytics | `lib/src/widgets/lx_enterprise_table.dart` | `LxEnterpriseTable(...)` |
| **Chart Widgets** — Reusable chart families for dashboards and reports. | Data & Analytics | `lib/src/widgets/lx_charts.dart` | `Chart widgets from the charts module` |
| **LxPagination** — Page navigation for large data collections. | Data & Analytics | `lib/src/widgets/lx_pagination.dart` | `LxPagination(...)` |
| **LxStatCard** — KPI and metric summary card. | Data & Analytics | `lib/src/widgets/lx_stat_card.dart` | `LxStatCard(...)` |
| **LxColumnPicker** — User-configurable table column visibility. | Data & Analytics | `lib/src/widgets/lx_column_picker.dart` | `LxColumnPicker(...)` |
| **LxFilterBar** — Composable filter and query controls. | Data & Analytics | `lib/src/widgets/lx_filter_bar.dart` | `LxFilterBar(...)` |
| **LxProgressBar** — Determinate progress and completion feedback. | Feedback | `lib/src/widgets/lx_progress_bar.dart` | `LxProgressBar(...)` |
| **LxSkeleton** — Loading placeholders for content layouts. | Feedback | `lib/src/widgets/lx_skeleton.dart` | `LxSkeleton(...)` |
| **LxToast** — Transient status messages and confirmations. | Feedback | `lib/src/widgets/lx_toast.dart` | `showLxToast(...)` |
| **LxEmptyState** — Helpful empty and no-results states. | Feedback | `lib/src/widgets/lx_empty_state.dart` | `LxEmptyState(...)` |
| **LxErrorState** — Error presentation with recovery actions. | Feedback | `lib/src/widgets/lx_error_state.dart` | `LxErrorState(...)` |
| **LxConfirmDialog** — Confirmation dialog for important actions. | Feedback | `lib/src/widgets/lx_confirm_dialog.dart` | `LxConfirmDialog(...)` |
| **LxStatusChip** — Compact semantic status indicator. | Feedback | `lib/src/widgets/lx_status_chip.dart` | `LxStatusChip(...)` |
| **LxNotificationsPopover** — Notification list in an anchored popover. | Feedback | `lib/src/widgets/lx_notifications_popover.dart` | `LxNotificationMenu(...)` |
| **LxAvatar** — User and entity identity presentation. | Identity & Content | `lib/src/widgets/lx_avatar.dart` | `LxAvatar(...)` |
| **LxBrandMark** — Brand mark and identity lockups. | Identity & Content | `lib/src/widgets/lx_brand_mark.dart` | `LxBrandMark(...)` |
| **LxImage** — Consistent image presentation and loading behavior. | Identity & Content | `lib/src/widgets/lx_image.dart` | `LxImage(...)` |
| **LxListTile** — Reusable leading/content/trailing row. | Identity & Content | `lib/src/widgets/lx_list_tile.dart` | `LxListTile(...)` |
| **LxTreeView** — Expandable hierarchical data navigation with optional selection. | Navigation | `lib/src/widgets/lx_tree_view.dart` | `LxTreeView(...)` |
| **LxInfoRow** — Label/value information row. | Identity & Content | `lib/src/widgets/lx_info_row.dart` | `LxInfoRow(...)` |
| **LxChatBubble** — Message bubble for conversational interfaces. | Communication | `lib/src/widgets/lx_chat_bubble.dart` | `LxChatBubble(...)` |
| **LxChatComposer** — Message composer with attachments and actions. | Communication | `lib/src/widgets/lx_chat_composer.dart` | `LxChatComposer(...)` |
| **LxChatMedia** — Media previews for conversation content. | Communication | `lib/src/widgets/lx_chat_media.dart` | `LxChatMedia(...)` |
| **LxConversationTile** — Conversation preview row with metadata. | Communication | `lib/src/widgets/lx_conversation_tile.dart` | `LxConversationTile(...)` |
| **LxFileUpload** — File selection and upload progress UI. | Files & Capture | `lib/src/widgets/lx_file_upload.dart` | `LxFileUpload(...)` |
| **LxSignaturePad** — Signature capture surface. | Files & Capture | `lib/src/widgets/lx_signature_pad.dart` | `LxSignaturePad(...)` |
| **LxReceiptCard** — Receipt layout for transaction summaries. | Files & Capture | `lib/src/widgets/lx_receipt_card.dart` | `LxReceiptCard(...)` |
| **LxCapture** — Capture and export helpers for visual content. | Files & Capture | `lib/src/widgets/lx_capture.dart` | `LxCapture(...)` |
| **LxDeliveryTracking** — Delivery status and tracking presentation. | Maps & Logistics | `lib/src/widgets/lx_delivery_tracking.dart` | `LxDeliveryTracking(...)` |
| **LxMapOverlays** — Map controls, markers and overlay surfaces. | Maps & Logistics | `lib/src/widgets/lx_map_overlays.dart` | `Map overlay widgets` |
| **LxProductCard** — Product tile for catalog and shopping experiences. | Commerce | `lib/src/widgets/lx_product_card.dart` | `LxProductCard(...)` |
| **LxCheckout** — Checkout and order completion patterns. | Commerce | `lib/src/widgets/lx_checkout.dart` | `LxCheckout(...)` |
| **LxMarketing** — Promotional and campaign-oriented surfaces. | Commerce | `lib/src/widgets/lx_marketing.dart` | `Marketing widgets` |
| **LxVisualEffects** — Glass, glow, material and compositing effects. | Visual & Motion | `lib/src/widgets/lx_visual_effects.dart` | `Visual effect widgets` |
| **LxVisualEngine** — Lighting, depth, shadow and parallax primitives. | Visual & Motion | `lib/src/widgets/lx_visual_engine.dart` | `Visual engine widgets` |
| **LxMotionEngine** — Reusable motion presets and animated primitives. | Visual & Motion | `lib/src/widgets/lx_motion_engine.dart` | `Motion engine widgets` |
| **LxEntrance** — Entrance and reveal animation helpers. | Visual & Motion | `lib/src/widgets/lx_entrance.dart` | `LxEntrance(...)` |
| **LxThemeStudio** — Runtime theme customization controls. | Theming | `lib/src/widgets/lx_theme_studio.dart` | `LxThemeStudio(...)` |
| **LxResponsive** — Responsive breakpoints and adaptive layout helpers. | Foundations | `lib/src/responsive/lx_responsive.dart` | `LxResponsiveBuilder(...)` |
| **LxTokens** — Semantic design tokens for color, spacing and typography. | Foundations | `lib/src/tokens/lx_tokens.dart` | `LxTokens.of(context)` |
| **LxTypography** — Shared typography scales and text styles. | Foundations | `lib/src/tokens/lx_typography.dart` | `LxText.heading(...)` |
| **LxActionMenu** — Contextual action menus for rows, cards and toolbars. | Navigation | `lib/src/widgets/lx_action_menu.dart` | `LxActionMenu(...)` |
| **LxAuthLayout** — Reusable authentication page composition. | Application Patterns | `lib/src/widgets/lx_auth_layout.dart` | `LxAuthLayout(...)` |
| **LxBadge** — Compact count and status badge. | Feedback | `lib/src/widgets/lx_badge.dart` | `LxBadge(count: 3, child: Icon(Icons.notifications))` |
| **LxCategoryBar** — Scrollable category and section selector. | Navigation | `lib/src/widgets/lx_category_bar.dart` | `LxCategoryBar(...)` |
| **LxContextMenu** — Context-sensitive actions for pointer and touch interfaces. | Navigation | `lib/src/widgets/lx_context_menu.dart` | `LxContextMenu(...)` |
| **LxExpansionCard** — Expandable content surface with a coordinated header. | Surfaces | `lib/src/widgets/lx_expansion_card.dart` | `LxExpansionCard(...)` |
| **Feedback Surfaces** — Reusable alert, banner and feedback presentation patterns. | Feedback | `lib/src/widgets/lx_feedback_surfaces.dart` | `Feedback surface widgets` |
| **Loading States** — Loading indicators and content placeholders. | Feedback | `lib/src/widgets/lx_loading_states.dart` | `Loading state widgets` |
| **Navigation Types** — Shared navigation item and destination models. | Foundations | `lib/src/widgets/lx_navigation_types.dart` | `LxNavEntry(...)` |
| **LxPageHeader** — Responsive page title, subtitle, badge and action header. | Application Patterns | `lib/src/widgets/lx_page_header.dart` | `LxPageHeader(title: 'Overview')` |
| **LxPickerSheet** — Mobile-friendly picker sheet pattern. | Overlays | `lib/src/widgets/lx_picker_sheet.dart` | `LxPickerSheet(...)` |
| **LxPopover** — Anchored floating content and contextual surfaces. | Overlays | `lib/src/widgets/lx_popover.dart` | `LxPopover(...)` |
| **LxSectionHeader** — Consistent section heading with optional leading icon. | Application Patterns | `lib/src/widgets/lx_section_header.dart` | `LxSectionHeader(title: 'Details')` |
| **LxSheet** — Modal and bottom-sheet composition helpers. | Overlays | `lib/src/widgets/lx_sheet.dart` | `LxSheet(...)` |
| **LxSpeedDial** — Expandable floating action menu. | Navigation | `lib/src/widgets/lx_speed_dial.dart` | `LxSpeedDial(...)` |
| **LxSplitView** — Resizable multi-pane application layout. | Layouts | `lib/src/widgets/lx_split_view.dart` | `LxSplitView(...)` |
| **LxStickyFooterBar** — Persistent bottom action area for long forms and checkout. | Application Patterns | `lib/src/widgets/lx_sticky_footer_bar.dart` | `LxStickyFooterBar(...)` |
| **LxText** — Semantic text styles with typography and gradient options. | Foundations | `lib/src/widgets/lx_text.dart` | `LxText.heading('Section title')` |
| **LxWindowBar** — Desktop window title bar and window actions. | Navigation | `lib/src/widgets/lx_window_bar.dart` | `LxWindowBar(title: 'Workspace')` |
| **Foundation Tokens** — Semantic elevation, motion, radius and interaction token scales. | Foundations | `lib/src/tokens/lx_foundation_tokens.dart` | `LxFoundationTokens(...)` |
| **Color Palette** — Brand and semantic color palette definitions. | Foundations | `lib/src/tokens/lx_palette.dart` | `const LxPalette.standard()` |
| **Spacing Tokens** — Consistent spacing scale and layout rhythm. | Foundations | `lib/src/tokens/lx_spacing.dart` | `LxSpacing(...)` |
| **Theme Model** — Theme data model and surface configuration. | Theming | `lib/src/tokens/lx_theme.dart` | `LxTheme.build(tokens)` |
| **Theme Controller** — Runtime theme state, presets and appearance controls. | Theming | `lib/src/tokens/lx_theme_controller.dart` | `LxThemeController()` |
| **LxShimmer** — Animated gradient sweep used as a loading sheen. | Visual & Motion | `lib/src/widgets/lx_motion_engine.dart` | `LxShimmer(child: content)` |
| **LxMorph** — Progress-driven content morph between two widgets. | Visual & Motion | `lib/src/widgets/lx_motion_engine.dart` | `LxMorph(progress: t, child: content)` |
| **LxConfetti** — Deterministic celebratory confetti burst with a controller. | Visual & Motion | `lib/src/widgets/lx_motion_engine.dart` | `LxConfetti(controller: controller, child: content)` |
| **LxDepthTheme** — Inherited depth preset that material surfaces opt into. | Visual & Motion | `lib/src/widgets/lx_visual_engine.dart` | `LxDepthTheme(preset: LxDepthPreset.metallic, child: content)` |
| **LxAmbientScene** — Ambient lighting backdrop that follows the pointer. | Visual & Motion | `lib/src/widgets/lx_visual_engine.dart` | `LxAmbientScene(preset: LxDepthPreset.neon, child: content)` |
| **LxCalendar** — Month calendar grid with event pills and navigation. | Scheduling | `lib/src/widgets/lx_calendar.dart` | `LxCalendar(events: events, initialMonth: DateTime.now())` |
| **LxScheduler** — Day timeline scheduler with overlapping event lanes. | Scheduling | `lib/src/widgets/lx_calendar.dart` | `LxScheduler(date: date, events: events)` |
| **LxAuditTimeline** — Vertical audit history with semantic tones and connectors. | Data & Analytics | `lib/src/widgets/lx_timeline.dart` | `LxAuditTimeline(entries: entries)` |
| **LxActivityFeed** — Grouped activity feed with relative timestamps. | Data & Analytics | `lib/src/widgets/lx_timeline.dart` | `LxActivityFeed(items: items)` |
| **LxAreaChart** — Smooth area chart with multiple series and stacking. | Data & Analytics | `lib/src/widgets/lx_charts_advanced.dart` | `LxAreaChart(series: series)` |
| **LxScatterChart** — Grouped scatter plot normalized to data bounds. | Data & Analytics | `lib/src/widgets/lx_charts_advanced.dart` | `LxScatterChart(series: series)` |
| **LxRadarChart** — Multi-axis radar chart for capability comparison. | Data & Analytics | `lib/src/widgets/lx_charts_advanced.dart` | `LxRadarChart(axes: axes, series: series)` |
| **LxHeatmap** — Calendar-style intensity heatmap grid. | Data & Analytics | `lib/src/widgets/lx_charts_advanced.dart` | `LxHeatmap(values: values)` |
| **LxFunnelChart** — Horizontal conversion funnel with drop-off labels. | Data & Analytics | `lib/src/widgets/lx_charts_advanced.dart` | `LxFunnelChart(stages: stages)` |
| **LxGaugeChart** — Semi-circular gauge for a single metric. | Data & Analytics | `lib/src/widgets/lx_charts_advanced.dart` | `LxGaugeChart(value: 72, label: "Uptime")` |
| **LxFinancialChart** — Candlestick chart with optional volume bars. | Data & Analytics | `lib/src/widgets/lx_charts_advanced.dart` | `LxFinancialChart(candles: candles)` |
| **LxSocialLoginButtons** — Brand-aware social provider sign-in buttons. | Auth & Security | `lib/src/widgets/lx_auth_security.dart` | `LxSocialLoginButtons(onSelected: onProvider)` |
| **LxBiometricPrompt** — Animated biometric scan ring with retry and fallback. | Auth & Security | `lib/src/widgets/lx_auth_security.dart` | `LxBiometricPrompt(status: status, onRetry: retry)` |
| **LxPasskeyPrompt** — Passkey sign-in card with verified state. | Auth & Security | `lib/src/widgets/lx_auth_security.dart` | `LxPasskeyPrompt(onContinue: continueFn)` |
| **LxTwoFactorPanel** — Two-factor step with OTP input, expiry and security key. | Auth & Security | `lib/src/widgets/lx_auth_security.dart` | `LxTwoFactorPanel(onVerify: verify)` |
| **LxSessionManager** — Signed-in device list with revoke actions. | Auth & Security | `lib/src/widgets/lx_auth_security.dart` | `LxSessionManager(sessions: sessions, onRevoke: revoke)` |
| **LxSecuritySummary** — Security posture summary for settings screens. | Auth & Security | `lib/src/widgets/lx_auth_security.dart` | `LxSecuritySummary(twoFactorEnabled: true, biometricEnabled: true, passkeyCount: 2, sessionCount: 3)` |
| **LxOnboardingCarousel** — Walkthrough carousel with indicators and finish action. | Application Patterns | `lib/src/widgets/lx_app_templates.dart` | `LxOnboardingCarousel(pages: pages, onFinished: done)` |
| **LxWizard** — Multi-step wizard with validation and optional steps. | Application Patterns | `lib/src/widgets/lx_app_templates.dart` | `LxWizard(steps: steps, onComplete: done)` |
| **LxSettingsLayout** — Grouped settings scaffold with dirty-state save bar. | Application Patterns | `lib/src/widgets/lx_app_templates.dart` | `LxSettingsLayout(children: sections)` |
| **LxSubscriptionCards** — Subscription pricing tiers with recommended highlight. | Application Patterns | `lib/src/widgets/lx_app_templates.dart` | `LxSubscriptionCards(plans: plans, selectedId: id, onSelect: select)` |
| **LxPermissionPrompt** — Permission request card with contextual actions. | Application Patterns | `lib/src/widgets/lx_app_templates.dart` | `LxPermissionPrompt(title: "Notifications", description: "...", icon: Icons.notifications, state: state, onRequest: request)` |
| **LxProfileLayout** — Responsive profile page with header and facts grid. | Application Patterns | `lib/src/widgets/lx_app_templates.dart` | `LxProfileLayout(header: LxProfileHeader(name: "Mona"))` |
| **LxColorPicker** — HSV color picker with hex input, optional alpha and dialog launcher. | Theming | `lib/src/widgets/lx_color_picker.dart` | `LxColorPicker(initialColor: color, onChanged: onChanged)` |
| **LxGradientEditor** — Two-stop gradient editor with angle control and color pickers. | Theming | `lib/src/widgets/lx_color_picker.dart` | `LxGradientEditor(startColor: a, endColor: b, angle: 45, onChanged: onChanged)` |
| **LxMarkdown** — Dependency-free markdown renderer with headings, lists, quotes, code and links. | Identity & Content | `lib/src/widgets/lx_markdown.dart` | `LxMarkdown(data: markdown)` |
| **LxMarkdownEditor** — Markdown editor with formatting toolbar and live preview. | Identity & Content | `lib/src/widgets/lx_markdown.dart` | `LxMarkdownEditor(controller: controller)` |
| **LxAudioWaveform** — Seekable audio waveform player surface with loading and error states. | Communication | `lib/src/widgets/lx_media.dart` | `LxAudioWaveform(progress: 0.4, duration: Duration(seconds: 90), onSeek: seek)` |
| **LxVideoSurface** — Video player surface with poster, controls, progress and fullscreen hook. | Communication | `lib/src/widgets/lx_media.dart` | `LxVideoSurface(poster: poster, progress: 0.3, duration: duration, onPlayPause: toggle)` |
| **LxAdvancedFilterBuilder** — Rule-based filter builder with per-field operators and value editors. | Forms | `lib/src/widgets/lx_advanced_filters.dart` | `LxAdvancedFilterBuilder(fields: fields, conditions: conditions, onChanged: onChanged)` |
| **LxFilterFacet** — Faceted value filter with optional search and multi-select. | Forms | `lib/src/widgets/lx_advanced_filters.dart` | `LxFilterFacet(label: "Status", values: values, selected: selected, onChanged: onChanged)` |
| **LxTimelineEditor** — Multi-track timeline editor with draggable clips, ruler and playhead. | Project & Workflow | `lib/src/widgets/lx_timeline_editor.dart` | `LxTimelineEditor(tracks: tracks, duration: 60, onChanged: onChanged)` |
| **LxFileManager** — File browser with breadcrumbs, search, multi-select and row actions. | Files & Capture | `lib/src/widgets/lx_file_manager.dart` | `LxFileManager(entries: entries, path: path, onOpenFolder: openFolder)` |
| **LxLocationPicker** — Location picker with search suggestions, map preview and geofence hints. | Maps & Logistics | `lib/src/widgets/lx_location_picker.dart` | `LxLocationPicker(suggestions: places, geofences: zones, onSelected: onSelected)` |
| **LxWorkflowBuilder** — Visual workflow canvas with draggable nodes, curved edges, pan, zoom and connect actions. | Project & Workflow | `lib/src/widgets/lx_workflow_builder.dart` | `LxWorkflowBuilder(nodes: nodes, edges: edges, onChanged: onChanged, onEdgeChanged: onEdges)` |
| **LxDashboardPage** — Composable dashboard page with header, KPI row, revenue chart and activity feed. | Application Patterns | `lib/src/views/lx_view_templates.dart` | `LxDashboardPage(kpis: kpis, revenuePoints: points, activity: items)` |
| **LxAuthPage** — Composable authentication page with login, register and reset modes. | Application Patterns | `lib/src/views/lx_view_templates.dart` | `LxAuthPage(mode: LxAuthFormMode.login, onSubmit: onSubmit)` |
| **LxEnterpriseTablePage** — Page chrome for LxEnterpriseTable: header, optional filter bar and responsive table. | ERP & Tables | `lib/src/views/lx_view_templates.dart` | `LxEnterpriseTablePage<T>(title: title, items: rows, columns: columns)` |
| **LxTooltip** — Token-aware tooltip with optional keyboard shortcut hint and high-contrast styling. | Feedback | `lib/src/widgets/lx_tooltip.dart` | `LxTooltip(message: 'Save changes', shortcut: 'Ctrl+S', child: icon)` |
| **LxChip** — Standalone interactive, selectable, and removable chip/tag component. | Actions | `lib/src/widgets/lx_chip.dart` | `LxChip(label: 'Active', selected: true, onTap: toggle)` |
| **LxImageGallery** — Responsive image grid with built-in zoomable, keyboard-navigable fullscreen lightbox. | Identity & Content | `lib/src/widgets/lx_image_gallery.dart` | `LxImageGallery(items: galleryItems)` |
| **LxSliverList** — Virtualized sliver list with built-in skeleton loading, empty/error states, and infinite scroll. | Data & Analytics | `lib/src/widgets/lx_sliver_list.dart` | `LxSliverList<T>(items: items, itemBuilder: (context, item, i) => tile)` |
| **LxStepper** — Multi-step progress indicator with clickable steps, animated connectors and error/skipped states. | Navigation | `lib/src/widgets/lx_stepper.dart` | `LxStepper(currentIndex: step, onStepTapped: select, steps: steps)` |
| **LxMentionField** — Text field with @mention autocomplete overlay and keyboard navigation. | Inputs | `lib/src/widgets/lx_mention_field.dart` | `LxMentionField(controller: c, mentions: users, onMentionSelected: pick)` |
| **LxReorderableList** — Drag-and-drop reorderable list with grab handles, keyboard move actions and optional undo. | Data & Analytics | `lib/src/widgets/lx_reorderable_list.dart` | `LxReorderableList<T>(items: items, onReorder: reorder, itemBuilder: row)` |
