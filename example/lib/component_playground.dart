// Playground code generator string templates and example UI widgets.
// ignore_for_file: always_use_package_imports, leading_newlines_in_multiline_strings, prefer_single_quotes, use_raw_strings, avoid_catching_errors, avoid_redundant_argument_values, prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

import 'component_catalog.dart';
import 'screenshot_download.dart';

/// Interactive component catalog for the example application.
/// It uses the package's public widgets and is not included in the package API.
class ComponentPlayground extends StatefulWidget {
  const ComponentPlayground({super.key});

  @override
  State<ComponentPlayground> createState() => _ComponentPlaygroundState();
}

class _ComponentPlaygroundState extends State<ComponentPlayground> {
  static const _components = [
    'Button',
    'Card',
    'Input',
    'Switch',
    'Badge',
    'Checkbox',
    'Segmented',
    'Progress',
    'Status',
    'Avatar',
    'Stat Card',
    'Empty State',
    'Skeleton',
    'Info Row',
    'Date Picker',
    'Dropdown',
    'Radio Group',
    'Tabs',
    'Pagination',
    'Breadcrumbs',
    'Search Bar',
    'Error State',
    'Form Section',
    'Page Header',
    'Onboarding',
    'Two Factor',
  ];
  List<LxComponentInfo> get _catalogItems => LxComponentCatalog.items;
  String _component = 'Button';
  LxButtonVariant _buttonVariant = LxButtonVariant.primary;
  LxSurfaceStyle _cardStyle = LxSurfaceStyle.elevated3D;
  LxInputVariant _inputVariant = LxInputVariant.outlined;
  bool _enabled = true;
  bool _switchValue = true;
  bool _loading = false;
  bool _previewRtl = false;
  bool _previewDark = false;
  bool _previewHighContrast = false;
  bool _showVariantGallery = false;
  bool _reduceMotion = false;
  String _previewViewport = 'Responsive';

  double? get _previewWidth => switch (_previewViewport) {
    'Mobile' => 360,
    'Tablet' => 768,
    'Desktop' => 1120,
    _ => null,
  };
  int _badgeCount = 4;
  bool _checkboxValue = true;
  String _segmentValue = 'Overview';
  double _progressValue = 0.68;
  DateTime? _selectedDate;
  String? _dropdownValue = 'Design';
  String _radioValue = 'monthly';
  int _tabIndex = 0;
  int _pageIndex = 2;
  LxStatusTone _statusTone = LxStatusTone.success;
  final _captureController = LxCaptureController();
  final _inputController = TextEditingController(text: 'Logixa Design System');
  final _searchController = TextEditingController(text: 'design tokens');

  @override
  void dispose() {
    _inputController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String get _snippet {
    final widgetSnippet = switch (_component) {
      'Button' =>
        """LxButton(
  label: 'Continue',
  variant: LxButtonVariant.${_buttonVariant.name},
  loading: $_loading,
  onPressed: () {},
)""",
      'Card' =>
        """LxCard(
  style: LxSurfaceStyle.${_cardStyle.name},
  tiltOnHover: true,
  child: const Text('Your content'),
)""",
      'Input' =>
        """LxInput(
  label: 'Project name',
  hint: 'Enter a name',
  variant: LxInputVariant.${_inputVariant.name},
  enabled: $_enabled,
)""",
      'Switch' =>
        '''LxSwitch(
  value: $_switchValue,
  onChanged: (value) {},
)''',
      'Badge' =>
        '''LxBadge(
  count: $_badgeCount,
  child: const Icon(Icons.notifications),
)''',
      'Checkbox' =>
        '''LxCheckbox(
  value: $_checkboxValue,
  onChanged: (value) {},
)''',
      'Segmented' =>
        """LxSegmentedControl<String>(
  options: const [
    LxSegmentOption(value: 'Overview', label: 'Overview'),
    LxSegmentOption(value: 'Activity', label: 'Activity'),
  ],
  selected: '$_segmentValue',
  onChanged: (value) {},
)""",
      'Progress' =>
        """LxProgressBar(
  value: $_progressValue,
  label: 'Project progress',
)""",
      'Status' =>
        """LxStatusChip(
  label: '${_statusTone.name}',
  tone: LxStatusTone.${_statusTone.name},
  showDot: true,
)""",
      'Breadcrumbs' =>
        """LxBreadcrumbs(items: const [
  LxBreadcrumbItem(label: 'Workspace'),
  LxBreadcrumbItem(label: 'Projects'),
  LxBreadcrumbItem(label: 'Details'),
])""",
      'Search Bar' =>
        """LxSearchBar(
  hint: 'Search projects',
  onChanged: (value) {},
)""",
      'Error State' =>
        """LxErrorState(
  title: 'Unable to load projects',
  subtitle: 'Check your connection and try again.',
  onRetry: () {},
)""",
      'Form Section' =>
        """LxFormSection(
  title: 'Project details',
  children: const [LxInput(label: 'Project name')],
)""",
      'Page Header' =>
        """LxPageHeader(
  title: 'Project overview',
  subtitle: 'Track work across your team',
  badge: 'Active',
)""",
      'Date Picker' =>
        """LxDatePickerField(
  label: 'Start date',
  value: null,
  onChanged: (date) {},
)""",
      'Onboarding' =>
        """LxOnboardingCarousel(
  pages: const [
    LxOnboardingPage(
      title: 'Welcome to Logixa',
      description: 'Design faster with a token-driven system.',
      icon: Icons.auto_awesome_rounded,
    ),
  ],
  onFinished: () {},
)""",
      'Two Factor' =>
        """LxTwoFactorPanel(
  onVerify: (code) {},
  title: 'Two-factor authentication',
  message: 'Enter the 6-digit code from your authenticator app.',
)""",
      'Dropdown' =>
        """LxDropdown<String>(
  label: 'Department',
  value: '$_dropdownValue',
  items: const ['Design', 'Engineering', 'Operations'],
  onChanged: (value) {},
)""",
      'Radio Group' =>
        """LxRadioGroup<String>(
  label: 'Billing cycle',
  value: '$_radioValue',
  options: const [
    LxRadioOption(value: 'monthly', title: 'Monthly'),
    LxRadioOption(value: 'yearly', title: 'Yearly'),
  ],
  onChanged: (value) {},
)""",
      'Tabs' =>
        """LxTabs(
  tabs: const [LxTabItem(label: 'Overview'), LxTabItem(label: 'Activity')],
  currentIndex: $_tabIndex,
  onChanged: (index) {},
)""",
      'Pagination' =>
        '''LxPagination(
  currentPage: $_pageIndex,
  totalPages: 8,
  onPageChanged: (page) {},
)''',
      'Empty State' =>
        """LxEmptyState(
  title: 'No projects yet',
  subtitle: 'Create your first project to get started.',
  icon: Icons.folder_open_rounded,
)""",
      'Skeleton' => '''LxSkeletonCard(lines: 3)''',
      'Info Row' =>
        """LxInfoRow(
  label: 'Workspace status',
  value: 'Active',
  icon: Icons.verified_rounded,
  bold: true,
)""",
      'Avatar' =>
        """LxAvatar(
  name: 'Logixa Team',
  showOnlineDot: true,
)""",
      _ =>
        r"""LxStatCard(
  title: 'Monthly revenue',
  value: '$24,800',
  icon: Icons.trending_up,
  trend: '+12.8%',
)""",
    };
    return """import 'package:flutter/material.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

// Generated usage example for $_component

$widgetSnippet""";
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: _snippet));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Widget code copied')));
  }

  Future<void> _exportPreview() async {
    await showLxScreenshotShareSheet(
      context: context,
      controller: _captureController,
      title: 'Export component preview',
      subtitle: 'High-resolution PNG • $_component',
      pixelRatio: 3,
      onSaveImage: (bytes) {
        try {
          final safeName = _component.toLowerCase().replaceAll(' ', '-');
          downloadPng(bytes, fileName: 'logixa-$safeName.png');
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('PNG export started')));
        } on UnsupportedError catch (error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error.message ?? 'PNG download is unavailable.'),
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LxPageHeader(
          title: 'LX Component Playground',
          subtitle: 'استكشف المكونات، عدّل خصائصها، وانسخ كود الاستخدام.',
          badge: '1.0.0',
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final controls = _buildControls(context);
            final preview = _buildPreview(context);
            if (constraints.maxWidth < 760) {
              return Column(
                children: [controls, const SizedBox(height: 16), preview],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 290, child: controls),
                const SizedBox(width: 16),
                Expanded(child: preview),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        _buildCodePanel(context),
        const SizedBox(height: 12),
        Text(
          'المعاينة تستخدم Widgets الفعلية. الوضع: ${_previewDark ? 'Dark' : 'Light'} • الاتجاه: ${_previewRtl ? 'RTL' : 'LTR'} • الحجم: $_previewViewport • Reduced motion: ${_reduceMotion ? 'On' : 'Off'}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  // The controls live inside a decorated LxCard, so SwitchListTile rows need
  // their own transparent Material to keep ink splashes and state layers
  // painted above the card surface.
  Widget _switchTile({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    String? subtitle,
  }) => Material(
    type: MaterialType.transparency,
    child: SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      value: value,
      onChanged: onChanged,
    ),
  );

  Widget _buildControls(BuildContext context) => LxCard(
    style: LxSurfaceStyle.soft,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Component', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: _component,
          decoration: const InputDecoration(labelText: 'Choose widget'),
          items: [
            for (final item in _components)
              DropdownMenuItem(value: item, child: Text(item)),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _component = value);
          },
        ),
        const SizedBox(height: 18),
        _switchTile(
          title: 'Dark preview',
          subtitle: 'Preview the selected widget in dark appearance',
          value: _previewDark,
          onChanged: (value) => setState(() => _previewDark = value),
        ),
        DropdownButtonFormField<String>(
          initialValue: _previewViewport,
          decoration: const InputDecoration(labelText: 'Preview viewport'),
          items: const ['Responsive', 'Mobile', 'Tablet', 'Desktop']
              .map(
                (value) => DropdownMenuItem(value: value, child: Text(value)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) setState(() => _previewViewport = value);
          },
        ),
        _switchTile(
          title: 'High contrast',
          subtitle: 'Increase foreground and border contrast',
          value: _previewHighContrast,
          onChanged: (value) => setState(() => _previewHighContrast = value),
        ),
        _switchTile(
          title: 'Reduced motion',
          subtitle: 'Ask animated widgets to minimize motion',
          value: _reduceMotion,
          onChanged: (value) => setState(() => _reduceMotion = value),
        ),
        _switchTile(
          title: 'Show variants gallery',
          subtitle: 'Compare available button and status variants',
          value: _showVariantGallery,
          onChanged: (value) => setState(() => _showVariantGallery = value),
        ),
        _switchTile(
          title: 'RTL preview',
          subtitle: 'Change text and layout direction',
          value: _previewRtl,
          onChanged: (value) => setState(() => _previewRtl = value),
        ),
        Text('Properties', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          'Live controls: 26 widgets • Catalog: ${_catalogItems.length} entries',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        if (_component == 'Button') ...[
          DropdownButtonFormField<LxButtonVariant>(
            initialValue: _buttonVariant,
            decoration: const InputDecoration(labelText: 'Variant'),
            items: [
              for (final value in LxButtonVariant.values)
                DropdownMenuItem(value: value, child: Text(value.name)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _buttonVariant = value);
            },
          ),
          _switchTile(
            title: 'Loading state',
            value: _loading,
            onChanged: (value) => setState(() => _loading = value),
          ),
        ] else if (_component == 'Card')
          DropdownButtonFormField<LxSurfaceStyle>(
            initialValue: _cardStyle,
            decoration: const InputDecoration(labelText: 'Surface style'),
            items: [
              for (final value in LxSurfaceStyle.values)
                DropdownMenuItem(value: value, child: Text(value.name)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _cardStyle = value);
            },
          )
        else if (_component == 'Input') ...[
          DropdownButtonFormField<LxInputVariant>(
            initialValue: _inputVariant,
            decoration: const InputDecoration(labelText: 'Variant'),
            items: [
              for (final value in LxInputVariant.values)
                DropdownMenuItem(value: value, child: Text(value.name)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _inputVariant = value);
            },
          ),
          _switchTile(
            title: 'Enabled',
            value: _enabled,
            onChanged: (value) => setState(() => _enabled = value),
          ),
        ] else if (_component == 'Switch')
          _switchTile(
            title: 'Switch value',
            value: _switchValue,
            onChanged: (value) => setState(() => _switchValue = value),
          )
        else if (_component == 'Badge')
          Row(
            children: [
              const Expanded(child: Text('Notification count')),
              IconButton(
                onPressed: _badgeCount > 0
                    ? () => setState(() => _badgeCount--)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('$_badgeCount'),
              IconButton(
                onPressed: () => setState(() => _badgeCount++),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          )
        else if (_component == 'Checkbox')
          _switchTile(
            title: 'Checked',
            value: _checkboxValue,
            onChanged: (value) => setState(() => _checkboxValue = value),
          )
        else if (_component == 'Segmented')
          const Text('Select Overview or Activity in the live preview.')
        else if (_component == 'Progress') ...[
          Text('Progress: ${(_progressValue * 100).round()}%'),
          Slider(
            value: _progressValue,
            onChanged: (value) => setState(() => _progressValue = value),
          ),
        ] else if (_component == 'Status')
          DropdownButtonFormField<LxStatusTone>(
            initialValue: _statusTone,
            decoration: const InputDecoration(labelText: 'Status tone'),
            items: [
              for (final value in LxStatusTone.values)
                DropdownMenuItem(value: value, child: Text(value.name)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _statusTone = value);
            },
          )
        else if (_component == 'Avatar')
          const Text('Avatar initials and online indicator are enabled.')
        else if (_component == 'Date Picker')
          const Text('Choose a date in the live preview.')
        else if (_component == 'Breadcrumbs')
          const Text('Navigate the breadcrumb items in the live preview.')
        else if (_component == 'Search Bar')
          const Text('Type in the search field to inspect its state.')
        else if (_component == 'Error State')
          const Text('Inspect the retry action in the live preview.')
        else if (_component == 'Form Section')
          const Text('Responsive form composition with two fields.')
        else if (_component == 'Page Header')
          const Text('Page title, subtitle and badge composition.')
        else if (_component == 'Dropdown')
          const Text('Choose a department in the live preview.')
        else if (_component == 'Radio Group')
          const Text('Choose a billing cycle in the live preview.')
        else if (_component == 'Tabs')
          const Text('Switch tabs in the live preview.')
        else if (_component == 'Pagination')
          Text('Current page: $_pageIndex of 8')
        else
          const Text('KPI card preview with trend indicator.'),
      ],
    ),
  );

  Widget _buildPreview(BuildContext context) => LxCard(
    style: LxSurfaceStyle.elevated3D,
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Live preview',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: 'Export preview as PNG',
              onPressed: _exportPreview,
              icon: const Icon(Icons.download_for_offline_outlined),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Theme(
          data: _buildPreviewTheme(context),
          child: Builder(
            builder: (previewContext) => LayoutBuilder(
              builder: (_, canvasConstraints) {
                final canvasWidth = _previewWidth ?? canvasConstraints.maxWidth;
                return LxCaptureArea(
                  controller: _captureController,
                  padding: const EdgeInsets.all(12),
                  backgroundColor: Theme.of(previewContext).colorScheme.surface,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: canvasWidth,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 230),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(previewContext).colorScheme.surface,
                          border: Border.all(
                            color: Theme.of(previewContext)
                                .colorScheme
                                .outlineVariant,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: MediaQuery(
                          data: MediaQuery.of(previewContext)
                              .copyWith(disableAnimations: _reduceMotion),
                          child: Directionality(
                            textDirection: _previewRtl
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            child: Center(
                              child: _showVariantGallery
                                  ? _buildVariantGallery()
                                  : _selectedWidget(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    ),
  );

  ThemeData _buildPreviewTheme(BuildContext context) {
    final brightness = _previewDark ? Brightness.dark : Brightness.light;
    final baseScheme = ColorScheme.fromSeed(
      seedColor: Theme.of(context).colorScheme.primary,
      brightness: brightness,
    );
    final scheme = _previewHighContrast
        ? baseScheme.copyWith(
            surface: _previewDark ? Colors.black : Colors.white,
            onSurface: _previewDark ? Colors.white : Colors.black,
            primary: _previewDark ? Colors.yellow : Colors.black,
            onPrimary: _previewDark ? Colors.black : Colors.white,
            outline: _previewDark ? Colors.white : Colors.black,
            outlineVariant: _previewDark ? Colors.white : Colors.black,
          )
        : baseScheme;
    return Theme.of(context).copyWith(
      brightness: brightness,
      colorScheme: scheme,
      textTheme: Theme.of(context).textTheme
          .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface),
    );
  }

  Widget _buildVariantGallery() {
    if (_component == 'Card') {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final style in LxSurfaceStyle.values)
            SizedBox(
              width: 180,
              child: LxCard(
                style: style,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      style.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    const Text('Surface appearance'),
                  ],
                ),
              ),
            ),
        ],
      );
    }
    if (_component == 'Input') {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final variant in LxInputVariant.values)
            SizedBox(
              width: 240,
              child: LxInput(
                label: variant.name,
                hint: 'Enter a value',
                variant: variant,
              ),
            ),
          for (final status in LxInputStatus.values)
            SizedBox(
              width: 240,
              child: LxInput(
                label: '${status.name} state',
                hint: 'Validation preview',
                status: status,
                statusMessage: status == LxInputStatus.normal
                    ? null
                    : '${status.name.toUpperCase()} feedback',
              ),
            ),
        ],
      );
    }
    if (_component == 'Avatar') {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 24,
        children: [
          for (final size in [32.0, 44.0, 60.0, 76.0])
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LxAvatar(name: 'Logixa Team', size: size, showOnlineDot: true),
                const SizedBox(height: 6),
                Text('${size.toInt()} px'),
              ],
            ),
        ],
      );
    }
    if (_component == 'Button') {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final variant in LxButtonVariant.values)
            LxButton(label: variant.name, variant: variant, onPressed: () {}),
          for (final size in LxButtonSize.values)
            LxButton(label: '${size.name} size', size: size, onPressed: () {}),
          LxButton(label: 'Loading', loading: true, onPressed: () {}),
          const LxButton(label: 'Disabled', onPressed: null),
        ],
      );
    }
    if (_component == 'Status') {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final tone in LxStatusTone.values)
            LxStatusChip(
              label: tone.name.toUpperCase(),
              tone: tone,
              showDot: true,
            ),
        ],
      );
    }
    if (_component == 'Checkbox') {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 20,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LxCheckbox(value: false, onChanged: (_) {}),
              const Text('Unchecked'),
            ],
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LxCheckbox(value: true, onChanged: (_) {}),
              const Text('Checked'),
            ],
          ),
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LxCheckbox(value: true, enabled: false, onChanged: null),
              Text('Disabled'),
            ],
          ),
        ],
      );
    }
    if (_component == 'Switch') {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 24,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LxSwitch(value: false, onChanged: (_) {}),
              const Text('Off'),
            ],
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LxSwitch(value: true, onChanged: (_) {}),
              const Text('On'),
            ],
          ),
        ],
      );
    }
    if (_component == 'Badge') {
      return const Wrap(
        alignment: WrapAlignment.center,
        spacing: 24,
        children: [
          LxBadge(
            count: 0,
            child: Icon(Icons.notifications_outlined, size: 34),
          ),
          LxBadge(
            count: 4,
            child: Icon(Icons.notifications_outlined, size: 34),
          ),
          LxBadge(
            count: 99,
            child: Icon(Icons.notifications_outlined, size: 34),
          ),
        ],
      );
    }
    if (_component == 'Progress') {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final value in [0.2, 0.68, 1.0]) ...[
            LxProgressBar(value: value, label: '${(value * 100).round()}%'),
            const SizedBox(height: 14),
          ],
        ],
      );
    }
    if (_component == 'Segmented') {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          for (final selected in ['Overview', 'Activity'])
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Selected: $selected'),
                const SizedBox(height: 6),
                LxSegmentedControl<String>(
                  options: const [
                    LxSegmentOption(value: 'Overview', label: 'Overview'),
                    LxSegmentOption(value: 'Activity', label: 'Activity'),
                  ],
                  selected: selected,
                  onChanged: (_) {},
                ),
              ],
            ),
        ],
      );
    }
    if (_component == 'Tabs') {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final selected in [0, 1, 2]) ...[
            LxTabs(
              tabs: const [
                LxTabItem(label: 'Overview'),
                LxTabItem(label: 'Activity', badge: '3'),
                LxTabItem(label: 'Settings'),
              ],
              currentIndex: selected,
              onChanged: (_) {},
            ),
            const SizedBox(height: 10),
          ],
        ],
      );
    }
    if (_component == 'Pagination') {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 18,
        runSpacing: 14,
        children: [
          for (final page in [1, 4, 8])
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Page $page of 8'),
                const SizedBox(height: 6),
                LxPagination(
                  currentPage: page,
                  totalPages: 8,
                  onPageChanged: (_) {},
                ),
              ],
            ),
        ],
      );
    }
    if (_component == 'Radio Group') {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 20,
        runSpacing: 12,
        children: [
          for (final value in ['monthly', 'yearly'])
            SizedBox(
              width: 260,
              child: LxRadioGroup<String>(
                label: 'Billing cycle • ${value.toUpperCase()}',
                value: value,
                options: const [
                  LxRadioOption(value: 'monthly', title: 'Monthly'),
                  LxRadioOption(value: 'yearly', title: 'Yearly'),
                ],
                onChanged: (_) {},
              ),
            ),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('State gallery for this component'),
        const SizedBox(height: 12),
        _selectedWidget(),
      ],
    );
  }

  Widget _selectedWidget() => switch (_component) {
    'Button' => LxButton(
      label: 'Continue',
      variant: _buttonVariant,
      loading: _loading,
      onPressed: () {},
    ),
    'Card' => SizedBox(
      width: 260,
      child: LxCard(
        style: _cardStyle,
        tiltOnHover: true,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome_rounded, size: 34),
            SizedBox(height: 10),
            Text('Beautiful by design'),
            SizedBox(height: 4),
            Text('Reusable surface component'),
          ],
        ),
      ),
    ),
    'Input' => SizedBox(
      width: 300,
      child: LxInput(
        label: 'Project name',
        hint: 'Enter a name',
        controller: _inputController,
        variant: _inputVariant,
        enabled: _enabled,
        clearable: true,
      ),
    ),
    'Switch' => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Enable feature'),
        const SizedBox(width: 16),
        LxSwitch(
          value: _switchValue,
          onChanged: (value) => setState(() => _switchValue = value),
        ),
      ],
    ),
    'Badge' => LxBadge(
      count: _badgeCount,
      child: const Padding(
        padding: EdgeInsets.all(12),
        child: Icon(Icons.notifications_rounded, size: 42),
      ),
    ),
    'Checkbox' => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LxCheckbox(
          value: _checkboxValue,
          onChanged: (value) => setState(() => _checkboxValue = value ?? false),
        ),
        const SizedBox(width: 10),
        const Text('Accept terms'),
      ],
    ),
    'Segmented' => LxSegmentedControl<String>(
      options: const [
        LxSegmentOption(
          value: 'Overview',
          label: 'Overview',
          icon: Icons.dashboard_outlined,
        ),
        LxSegmentOption(
          value: 'Activity',
          label: 'Activity',
          icon: Icons.bolt_outlined,
        ),
      ],
      selected: _segmentValue,
      onChanged: (value) => setState(() => _segmentValue = value),
    ),
    'Progress' => SizedBox(
      width: 300,
      child: LxProgressBar(value: _progressValue, label: 'Project progress'),
    ),
    'Status' => LxStatusChip(
      label: _statusTone.name.toUpperCase(),
      tone: _statusTone,
      showDot: true,
    ),
    'Avatar' => const LxAvatar(
      name: 'Logixa Team',
      size: 64,
      showOnlineDot: true,
    ),
    'Breadcrumbs' => const LxBreadcrumbs(
      items: [
        LxBreadcrumbItem(label: 'Workspace', icon: Icons.workspaces_outline),
        LxBreadcrumbItem(label: 'Projects', icon: Icons.folder_outlined),
        LxBreadcrumbItem(label: 'Details', icon: Icons.description_outlined),
      ],
    ),
    'Search Bar' => SizedBox(
      width: 320,
      child: LxSearchBar(
        hint: 'Search projects and tasks',
        controller: _searchController,
        onChanged: (_) {},
      ),
    ),
    'Error State' => const SizedBox(
      width: 340,
      child: LxErrorState(
        title: 'Unable to load projects',
        subtitle: 'Check your connection and try again.',
        retryLabel: 'Retry',
        wrappedInCard: false,
      ),
    ),
    'Form Section' => const LxFormSection(
      title: 'Project details',
      subtitle: 'Basic workspace information',
      icon: Icons.folder_open_outlined,
      columns: 1,
      children: [
        LxInput(label: 'Project name', hint: 'e.g. Website redesign'),
        LxInput(label: 'Project code', hint: 'e.g. WEB-024'),
      ],
    ),
    'Page Header' => const LxPageHeader(
      title: 'Project overview',
      subtitle: 'Track work across your team',
      badge: 'Active',
      actions: [Icon(Icons.more_horiz_rounded)],
    ),
    'Onboarding' => LxOnboardingCarousel(
      pages: const [
        LxOnboardingPage(
          title: 'Welcome to Logixa',
          description: 'Design faster with a token-driven system.',
          icon: Icons.auto_awesome_rounded,
        ),
        LxOnboardingPage(
          title: 'Beautiful by default',
          description: 'Glass, glow and 3D depth are built in.',
          icon: Icons.layers_rounded,
          accentColor: Colors.teal,
        ),
        LxOnboardingPage(
          title: 'Ready for production',
          description: 'Accessible, responsive and themeable.',
          icon: Icons.verified_user_rounded,
          accentColor: Colors.indigo,
        ),
      ],
      onFinished: () {},
    ),
    'Two Factor' => LxTwoFactorPanel(
      onVerify: (code) {},
      onResend: () {},
      onUseRecoveryCode: () {},
    ),
    'Date Picker' => SizedBox(
      width: 300,
      child: LxDatePickerField(
        label: 'Project start date',
        value: _selectedDate,
        firstDate: DateTime(2020),
        lastDate: DateTime(2035),
        onChanged: (value) => setState(() => _selectedDate = value),
      ),
    ),
    'Dropdown' => SizedBox(
      width: 300,
      child: LxDropdown<String>(
        label: 'Department',
        hint: 'Choose a department',
        value: _dropdownValue,
        items: const ['Design', 'Engineering', 'Operations'],
        searchable: true,
        onChanged: (value) => setState(() => _dropdownValue = value),
      ),
    ),
    'Radio Group' => SizedBox(
      width: 320,
      child: LxRadioGroup<String>(
        label: 'Billing cycle',
        value: _radioValue,
        options: const [
          LxRadioOption(
            value: 'monthly',
            title: 'Monthly',
            subtitle: 'Billed every month',
            icon: Icons.calendar_month,
          ),
          LxRadioOption(
            value: 'yearly',
            title: 'Yearly',
            subtitle: 'Save with annual billing',
            icon: Icons.event_available,
          ),
        ],
        onChanged: (value) => setState(() => _radioValue = value),
      ),
    ),
    'Tabs' => LxTabs(
      tabs: const [
        LxTabItem(label: 'Overview', icon: Icons.dashboard_outlined),
        LxTabItem(label: 'Activity', icon: Icons.bolt_outlined, badge: '3'),
        LxTabItem(label: 'Settings', icon: Icons.settings_outlined),
      ],
      currentIndex: _tabIndex,
      onChanged: (value) => setState(() => _tabIndex = value),
    ),
    'Pagination' => LxPagination(
      currentPage: _pageIndex,
      totalPages: 8,
      summary: 'Showing 21–30 of 80',
      onPageChanged: (value) => setState(() => _pageIndex = value),
    ),
    'Empty State' => const LxEmptyState(
      title: 'No projects yet',
      subtitle: 'Create your first project to get started.',
      icon: Icons.folder_open_rounded,
    ),
    'Skeleton' => const SizedBox(width: 300, child: LxSkeletonCard(lines: 2)),
    'Info Row' => const SizedBox(
      width: 320,
      child: LxInfoRow(
        label: 'Workspace status',
        value: 'Active',
        icon: Icons.verified_rounded,
        bold: true,
      ),
    ),
    _ => const SizedBox(
      width: 320,
      child: LxStatCard(
        title: 'Monthly revenue',
        value: r'$24,800',
        icon: Icons.trending_up_rounded,
        subtitle: 'Compared with last month',
        trend: '+12.8%',
      ),
    ),
  };

  Widget _buildCodePanel(BuildContext context) => LxCard(
    style: LxSurfaceStyle.soft,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Generated usage',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            LxButton(
              label: 'Copy code',
              icon: Icons.copy_rounded,
              size: LxButtonSize.small,
              variant: LxButtonVariant.secondary,
              onPressed: _copyCode,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: SelectableText(
            _snippet,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
      ],
    ),
  );
}
