import 'package:flutter/material.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

import 'package:logixa_design_system_example/adaptive_panel.dart';
import 'package:logixa_design_system_example/component_explorer.dart';
import 'package:logixa_design_system_example/component_playground.dart';
import 'package:logixa_design_system_example/mock_api_page.dart';
import 'package:logixa_design_system_example/token_explorer_page.dart';
import 'package:logixa_design_system_example/view_templates_showcase.dart';

void main() => runApp(const GalleryApp());

class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

/// Paints a faint blueprint grid behind the shell so full-height pages
/// (dashboard, tables, templates) have something physical to sit on while
/// scrolling through the scrollable showcase pages.
class _BlueprintGridPainter extends CustomPainter {
  const _BlueprintGridPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const step = 28.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = 0.0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BlueprintGridPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _BlueprintBackground extends StatelessWidget {
  const _BlueprintBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = LxTokens.of(context).palette;
    return CustomPaint(
      painter: _BlueprintGridPainter(palette.border.withValues(alpha: 0.18)),
      child: child,
    );
  }
}

class _GalleryAppState extends State<GalleryApp> {
  final LxThemeController _themeController = LxThemeController();

  /// Policy driven by the Adaptive Engine panel on the dashboard.
  LxAdaptivePolicy _adaptivePolicy = LxAdaptivePolicy.standard;

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LxThemeScope(
      controller: _themeController,
      child: AnimatedBuilder(
        animation: _themeController,
        builder: (BuildContext context, Widget? _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Logixa Design System',
            theme: _themeController.themeData,
            // The adaptive scope sits below MaterialApp so it can read the
            // platform MediaQuery and mirror reduced motion back into it.
            builder: (BuildContext context, Widget? child) {
              return LxAdaptiveScope(
                policy: _adaptivePolicy,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const GalleryHome(),
          );
        },
      ),
    );
  }
}

class _DemoProduct {
  const _DemoProduct({
    required this.name,
    required this.sku,
    required this.price,
    required this.stock,
  });

  final String name;
  final String sku;
  final double price;
  final int stock;
}

class GalleryHome extends StatefulWidget {
  const GalleryHome({super.key});

  @override
  State<GalleryHome> createState() => _GalleryHomeState();
}

class _GalleryHomeState extends State<GalleryHome> {
  String _route = '/dashboard';
  LxSidebarStyle _sidebarStyle = LxSidebarStyle.accordionCards;
  int _qty = 2;
  bool _fav = true;
  bool _playingVoice = false;
  RangeValues _priceRange = const RangeValues(100, 800);
  TimeOfDay? _deliveryTime;
  List<String> _tags = <String>['VIP', 'توصيل سريع'];
  String _selectedCat = 'all';
  bool _savingOverlay = false;
  String? _selectedBranch = 'الفرع الرئيسي';
  List<String> _selectedRoles = <String>['مبيعات'];
  int _stockStep = 5;
  double _discountRate = 15;
  bool _offline = false;
  final LxCaptureController _receiptCapture = LxCaptureController();
  final LxSignatureController _signature = LxSignatureController();
  final List<String> _messages = <String>['تم شحن الطلب وجاري التوصيل الآن.'];

  @override
  void dispose() {
    _signature.dispose();
    super.dispose();
  }

  static const List<_DemoProduct> _products = <_DemoProduct>[
    _DemoProduct(
      name: 'سيخ فرامل CG زوفا',
      sku: 'SKU-003021',
      price: 35,
      stock: 10,
    ),
    _DemoProduct(
      name: 'كلبس كلاكس كبير',
      sku: 'SKU-003067',
      price: 5,
      stock: 50,
    ),
    _DemoProduct(
      name: 'سلك داخلي دبريش هندي',
      sku: 'SKU-003084',
      price: 20,
      stock: 40,
    ),
  ];

  static const List<LxNavEntry> _entries = <LxNavEntry>[
    LxNavEntry(
      route: '/dashboard',
      label: 'لوحة المتابعة',
      icon: Icons.insights_rounded,
      group: 'المركز التنفيذي',
      groupIcon: Icons.grid_view_rounded,
      showInBottomNav: true,
    ),
    LxNavEntry(
      route: '/erp',
      label: 'الجدول والإدخال',
      icon: Icons.inventory_2_outlined,
      group: 'العمليات والمخزون',
      groupIcon: Icons.storefront_rounded,
      badge: '348',
      showInBottomNav: true,
    ),
    LxNavEntry(
      route: '/chat',
      label: 'المحادثات والدعم',
      icon: Icons.chat_bubble_outline_rounded,
      group: 'التواصل والتوصيل',
      groupIcon: Icons.headset_mic_rounded,
      badge: '4',
      showInBottomNav: true,
    ),
    LxNavEntry(
      route: '/delivery',
      label: 'الخرائط والتوصيل',
      icon: Icons.local_shipping_outlined,
      group: 'التواصل والتوصيل',
      showInBottomNav: true,
    ),
    LxNavEntry(
      route: '/visual',
      label: 'معمل المؤثرات البصرية',
      icon: Icons.auto_awesome_rounded,
      group: 'التصميم والمؤثرات',
    ),
    LxNavEntry(
      route: '/playground',
      label: 'معرض المكونات التفاعلي',
      icon: Icons.widgets_rounded,
      group: 'التصميم والمؤثرات',
    ),
    LxNavEntry(
      route: '/explorer',
      label: 'مستكشف المكونات',
      icon: Icons.travel_explore_rounded,
      group: 'التصميم والمؤثرات',
    ),
    LxNavEntry(
      route: '/theme-studio',
      label: 'استوديو الثيمات',
      icon: Icons.palette_outlined,
      group: 'التصميم والمؤثرات',
    ),
    LxNavEntry(
      route: '/tokens',
      label: 'مستكشف التوكنز',
      icon: Icons.data_object_rounded,
      group: 'المبيعات والتسويق',
    ),
    LxNavEntry(
      route: '/store',
      label: 'المتجر والتسويق',
      icon: Icons.shopping_bag_outlined,
      group: 'المبيعات والتسويق',
      groupIcon: Icons.campaign_rounded,
    ),
    LxNavEntry(
      route: '/mock-api',
      label: 'Mock API',
      icon: Icons.cloud_outlined,
      group: 'المبيعات والتسويق',
    ),
    LxNavEntry(
      route: '/templates',
      label: 'قوالب الصفحات',
      icon: Icons.dashboard_customize_outlined,
      group: 'التصميم والمؤثرات',
    ),
  ];

  void _openPalette() {
    final themeCtrl = LxThemeScope.of(context);
    showLxCommandPalette(
      context: context,
      items: <LxCommandItem>[
        for (final entry in _entries)
          LxCommandItem(
            id: entry.route,
            title: entry.label,
            group: entry.group,
            icon: entry.icon,
            onExecute: () => setState(() => _route = entry.route),
          ),
        LxCommandItem(
          id: 'toggle_theme',
          title: themeCtrl.isDark ? 'تفعيل الوضع الفاتح' : 'تفعيل الوضع الداكن',
          group: 'الإعدادات',
          icon: Icons.dark_mode_rounded,
          shortcut: 'Alt+T',
          onExecute: themeCtrl.toggleDark,
        ),
        LxCommandItem(
          id: 'toggle_3d',
          title: themeCtrl.enable3D ? 'تعطيل عمق 3D' : 'تفعيل عمق 3D',
          group: 'الإعدادات',
          icon: Icons.layers_rounded,
          onExecute: themeCtrl.toggle3D,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeCtrl = LxThemeScope.of(context);

    return LxShell(
      location: _route,
      entries: _entries,
      groups: const <String>[
        'المركز التنفيذي',
        'العمليات والمخزون',
        'التواصل والتوصيل',
        'المبيعات والتسويق',
        'التصميم والمؤثرات',
      ],
      brandTitle: 'Logixa Suite',
      brandSubtitle: 'نظام التصميم الموحد',
      userLabel: 'Mostafa',
      userRole: 'مدير عام النظام',
      userMenuItems: const <LxActionMenuItem<String>>[
        LxActionMenuItem<String>(
          value: 'profile',
          label: 'الملف الشخصي',
          icon: Icons.person_outline_rounded,
        ),
        LxActionMenuItem<String>(
          value: 'settings',
          label: 'إعدادات الحساب',
          icon: Icons.settings_outlined,
        ),
        LxActionMenuItem<String>(
          value: 'logout',
          label: 'تسجيل الخروج',
          icon: Icons.logout_rounded,
          isDanger: true,
          dividerBefore: true,
        ),
      ],
      onUserMenuSelected: (String action) =>
          showLxToast(context: context, message: 'تم اختيار: $action'),
      sidebarStyle: _sidebarStyle,
      searchableSidebar: true,
      useBottomNavOnMobile: true,
      isDark: themeCtrl.isDark,
      onThemeToggle: themeCtrl.toggleDark,
      navbarActions: <Widget>[
        LxPillSelect<LxFontPreset>(
          value: LxFontPreset.values.firstWhere(
            (LxFontPreset p) => p.familyName == themeCtrl.fontFamily,
            orElse: () => LxFontPreset.cairo,
          ),
          icon: Icons.font_download_rounded,
          items: const <LxFontPreset>[
            LxFontPreset.cairo,
            LxFontPreset.tajawal,
            LxFontPreset.almarai,
            LxFontPreset.ibmPlexSansArabic,
            LxFontPreset.inter,
          ],
          itemLabel: (LxFontPreset p) => p.familyName,
          onSelected: themeCtrl.setFontPreset,
        ),
        const SizedBox(width: 8),
        LxNotificationMenu(
          items: const <LxNotificationItem>[
            LxNotificationItem(
              id: '1',
              title: 'طلب جديد #1042',
              body: 'تم استلام طلب توصيل جديد بقيمة 450 ج.م',
              time: 'منذ دقيقتين',
            ),
            LxNotificationItem(
              id: '2',
              title: 'تنبيه مخزون',
              body: 'صنف سيخ فرامل وصل للحد الأدنى',
              time: 'منذ ساعة',
              unread: false,
            ),
          ],
          onMarkAllRead: () {},
        ),
        const SizedBox(width: 8),
        LxPillSelect<LxSidebarStyle>(
          value: _sidebarStyle,
          icon: Icons.view_sidebar_rounded,
          items: LxSidebarStyle.values,
          itemLabel: (LxSidebarStyle s) => switch (s) {
            LxSidebarStyle.accordionCards => 'سايدبار بطاقات',
            LxSidebarStyle.brandDark => 'سايدبار داكن',
            LxSidebarStyle.surface3D => 'سايدبار 3D',
          },
          onSelected: (LxSidebarStyle s) => setState(() => _sidebarStyle = s),
        ),
      ],
      windowBar: LxWindowBar(
        title: 'Logixa Design System',
        subtitle: 'v1.4.0',
        center: LxCommandTrigger(onTap: _openPalette),
        onMinimize: () {},
        onMaximizeOrRestore: () {},
        onClose: () {},
      ),
      onNavigate: (String r) => setState(() => _route = r),
      onLogout: () {},
      child: _BlueprintBackground(
        child: switch (_route) {
          '/erp' => _buildErpSection(),
          '/chat' => _buildChatSection(),
          '/delivery' => _buildDeliverySection(),
          '/store' => _buildStoreSection(),
          '/visual' => _buildVisualLabSection(),
          '/theme-studio' => _buildThemeStudioSection(),
          '/tokens' => const SingleChildScrollView(child: TokenExplorerPage()),
          '/mock-api' => const SingleChildScrollView(child: MockApiPage()),
          '/templates' => const ViewTemplatesShowcase(),
          '/playground' => const ComponentPlayground(),
          '/explorer' => const ComponentExplorer(),
          _ => _buildDashboardSection(),
        },
      ),
    );
  }

  Widget _buildDashboardSection() {
    final themeCtrl = LxThemeScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LxPageHeader(
          title: 'لوحة المتابعة والتحليلات',
          subtitle: 'مؤشرات 3D ورسوم بيانية تفاعلية ولوحة أوامر Ctrl+K',
          badge: 'تحديث تلقائي',
          actions: <Widget>[
            LxButton(
              label: 'الأوامر السريعة',
              variant: LxButtonVariant.secondary,
              icon: Icons.bolt_rounded,
              onPressed: _openPalette,
            ),
            LxButton(
              label: themeCtrl.enable3D ? '3D مفعّل' : '3D معطّل',
              variant: LxButtonVariant.tonal,
              icon: Icons.layers_rounded,
              onPressed: themeCtrl.toggle3D,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const LxAdaptiveGrid(
          children: <Widget>[
            LxStatCard(
              title: 'إجمالي المبيعات',
              value: '21,581.00 ج.م',
              icon: Icons.shopping_cart_outlined,
              trend: '+14%',
              accentEdge: true,
            ),
            LxStatCard(
              title: 'صافي الأرباح',
              value: '3,129.00 ج.م',
              icon: Icons.attach_money_rounded,
              accent: Color(0xFF10B981),
              trend: '+8.5%',
              accentEdge: true,
            ),
            LxStatCard(
              title: 'المصروفات',
              value: '615.00 ج.م',
              icon: Icons.bolt_rounded,
              accent: Color(0xFFF59E0B),
              trend: '-3%',
              trendPositive: false,
              accentEdge: true,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const LxAlertBanner(
          title: 'تحديث النظام جاهز',
          message: 'جميع بيانات الفروع متزامنة بالكامل في الوقت الفعلي.',
        ),
        const SizedBox(height: 16),
        LxCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const LxSectionHeader(
                title: 'نظام النصوص الموحد (LxText + Google Fonts)',
                icon: Icons.text_fields_rounded,
              ),
              const SizedBox(height: 12),
              LxText.display(
                'عنوان عرض رئيسي 3D',
                gradient: LxTokens.of(context).palette.primaryGradient,
              ),
              const SizedBox(height: 4),
              const LxText.heading('عنوان قسم رئيسي (Heading)'),
              const LxText.subheading('عنوان فرعي (Subheading)'),
              const LxText.body(
                'نص أساسي يتكيف تلقائياً مع الوضع الفاتح والداكن.',
              ),
              const LxText.caption('تلميح أو وصف ثانوي (Caption)'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  const LxText.number('12,450.00 ج.م'),
                  const LxText(
                    '15,000.00 ج.م',
                    tone: LxTextTone.muted,
                    decoration: TextDecoration.lineThrough,
                  ),
                  const LxText.label(
                    'نص قابل للتحديد والنسخ',
                    selectable: true,
                  ),
                  LxText.rich(
                    TextSpan(
                      text: 'الإجمالي شامل ',
                      children: <InlineSpan>[
                        TextSpan(
                          text: 'الضريبة 14%',
                          style: TextStyle(
                            color: LxTokens.of(context).palette.success,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const LxAdaptiveGrid(
          minItemWidth: 320,
          maxColumns: 3,
          children: <Widget>[
            LxCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  LxSectionHeader(
                    title: 'المبيعات اليومية',
                    icon: Icons.show_chart_rounded,
                    action: LxSparkline(
                      values: <double>[12, 18, 15, 25, 22, 34],
                    ),
                  ),
                  SizedBox(height: 14),
                  LxLineChart(
                    points: <LxChartPoint>[
                      LxChartPoint(label: 'السبت', value: 120),
                      LxChartPoint(label: 'الأحد', value: 340),
                      LxChartPoint(label: 'الإثنين', value: 210),
                      LxChartPoint(label: 'الثلاثاء', value: 490),
                      LxChartPoint(label: 'الأربعاء', value: 380),
                      LxChartPoint(label: 'الخميس', value: 620),
                    ],
                  ),
                ],
              ),
            ),
            LxCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  LxSectionHeader(
                    title: 'الأداء الشهري',
                    icon: Icons.bar_chart_rounded,
                  ),
                  SizedBox(height: 14),
                  LxBarChart(
                    points: <LxChartPoint>[
                      LxChartPoint(label: 'يناير', value: 42),
                      LxChartPoint(label: 'فبراير', value: 65),
                      LxChartPoint(label: 'مارس', value: 58),
                      LxChartPoint(label: 'أبريل', value: 88),
                      LxChartPoint(label: 'مايو', value: 94),
                    ],
                  ),
                ],
              ),
            ),
            LxCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  LxSectionHeader(
                    title: 'توزيع المبيعات',
                    icon: Icons.donut_large_rounded,
                  ),
                  SizedBox(height: 16),
                  LxDonutChart(
                    centerTitle: 'الطلبات',
                    centerValue: '420',
                    segments: <LxDonutSegment>[
                      LxDonutSegment(
                        label: 'نقدي',
                        value: 240,
                        color: Color(0xFF2563EB),
                      ),
                      LxDonutSegment(
                        label: 'توصيل',
                        value: 120,
                        color: Color(0xFF10B981),
                      ),
                      LxDonutSegment(
                        label: 'آجل',
                        value: 60,
                        color: Color(0xFFF59E0B),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildThemeStudioSection() {
    final controller = LxThemeScope.of(context);
    final gallery = context.findAncestorStateOfType<_GalleryAppState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LxPageHeader(
          title: 'LX Theme Studio',
          subtitle: 'خصص هوية التطبيق والثيم والعمق والحركة والاتجاه مباشرة',
          badge: 'v1.4.0',
          actions: <Widget>[
            LxButton(
              label: 'مستكشف التوكنز',
              variant: LxButtonVariant.secondary,
              icon: Icons.data_object_rounded,
              onPressed: () => setState(() => _route = '/tokens'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        LxThemeStudio(
          controller: controller,
          title: 'Live design controls',
          onChanged: (_) => setState(() {}),
        ),
        if (gallery != null) ...<Widget>[
          const SizedBox(height: 18),
          AdaptivePanel(
            policy: gallery._adaptivePolicy,
            preferReducedMotion: gallery._adaptivePolicy.preferReducedMotion,
            onPolicyChanged: (LxAdaptivePolicy policy) {
              gallery.setState(() => gallery._adaptivePolicy = policy);
            },
            highContrast: controller.highContrast,
            onHighContrastChanged: (bool value) {
              controller.setHighContrast(value);
              setState(() {});
            },
          ),
        ],
      ],
    );
  }

  Widget _buildVisualLabSection() {
    final accent = Theme.of(context).colorScheme.primary;
    final presets = <(String, LxMaterialPreset, String)>[
      ('مسطح', LxMaterialPreset.flat, 'واجهات عملية كثيفة البيانات'),
      ('مرتفع', LxMaterialPreset.elevated, 'عمق هادئ وظل ناعم'),
      ('نيومورفيك', LxMaterialPreset.neumorphic, 'إضاءة وظلال مزدوجة'),
      ('زجاج', LxMaterialPreset.glass, 'شفافية وطمس للخلفية'),
      ('زجاج مصنفر', LxMaterialPreset.frosted, 'سطح زجاجي أكثر كثافة'),
      ('معدني', LxMaterialPreset.metallic, 'انعكاس وتدرج معدني'),
      ('هولوجرافيك', LxMaterialPreset.holographic, 'ألوان ضوئية متعددة'),
      ('نيون', LxMaterialPreset.neon, 'إضاءة محيطية بارزة'),
    ];

    // Respect the adaptive engine: reduced/minimal tiers drop glass blur and
    // pointer lighting so low-end devices keep a steady frame rate.
    final adaptive = context.lxAdaptive;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const LxPageHeader(
          title: 'LX Visual Engine',
          subtitle: 'معاينة الخامات والإضاءة والعمق والحركة في مكان واحد',
          badge: 'v1.4.0',
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [
                accent.withValues(alpha: 0.16),
                accent.withValues(alpha: 0.035),
              ],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
          ),
          child: const LxParallax(
            intensity: 5,
            child: LxTiltSurface(
              maxTilt: 0.025,
              elevation: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'DESIGN BEYOND FLAT',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text('إضاءة تفاعلية وعمق محسوب وخامات مرنة قابلة للتخصيص.'),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Material presets',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 1100
                ? 4
                : constraints.maxWidth >= 650
                ? 2
                : 1;
            final width = (constraints.maxWidth - (columns - 1) * 14) / columns;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final item in presets)
                  SizedBox(
                    width: width,
                    height: 158,
                    child: LxMaterialSurface(
                      preset: adaptive.effectiveBlur
                          ? item.$2
                          : LxMaterialPreset.elevated,
                      lighting: LxLighting(
                        enabled: adaptive.effectiveLighting,
                        color: accent,
                        intensity: item.$2 == LxMaterialPreset.neon
                            ? 0.24
                            : 0.13,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            item.$1,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.$3,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        const Text(
          'Glass surface preview',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [accent, Theme.of(context).colorScheme.tertiary],
            ),
          ),
          child: const LxMaterialSurface(
            preset: LxMaterialPreset.frosted,
            blur: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'FROSTED PANEL',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 8),
                Text('تأثير الزجاج يعتمد على الخلفية الموجودة خلف السطح.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'ملاحظة أداء: استخدم الزجاج والطمس في المساحات المحدودة، وفضّل الخامات المسطحة أو المرتفعة داخل القوائم الطويلة.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildErpSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const LxPageHeader(
          title: 'الجدول المؤسسي وحالات الإدخال',
          subtitle: 'فرز الأعمدة، التحديد الجماعي، رفع المستندات، وحقول العملة والهاتف',
        ),
        const SizedBox(height: 16),
        LxEnterpriseTable<_DemoProduct>(
          items: _products,
          selectable: true,
          searchMatcher: (_DemoProduct p, String q) =>
              p.name.toLowerCase().contains(q) ||
              p.sku.toLowerCase().contains(q),
          onExportExcel: () {},
          onPrint: () {},
          onRefresh: () {},
          bulkActionsBuilder: (List<_DemoProduct> selected) => <Widget>[
            LxButton(
              label: 'طباعة ملصقات (${selected.length})',
              size: LxButtonSize.small,
              onPressed: () {},
            ),
          ],
          rowActionsBuilder: (_) => const <LxActionMenuItem<String>>[
            LxActionMenuItem<String>(
              value: 'view',
              label: 'تفاصيل الصنف',
              icon: Icons.visibility_outlined,
            ),
            LxActionMenuItem<String>(
              value: 'delete',
              label: 'حذف',
              icon: Icons.delete_outline_rounded,
              isDanger: true,
              dividerBefore: true,
            ),
          ],
          columns: <LxTableColumn<_DemoProduct>>[
            LxTableColumn<_DemoProduct>(
              key: 'name',
              label: 'الصنف',
              sortValue: (_DemoProduct p) => p.name,
              cellBuilder: (BuildContext _, _DemoProduct p) => Text(p.name),
            ),
            LxTableColumn<_DemoProduct>(
              key: 'sku',
              label: 'الباركود',
              cellBuilder: (BuildContext _, _DemoProduct p) =>
                  LxBarcodePill(code: p.sku),
            ),
            LxTableColumn<_DemoProduct>(
              key: 'price',
              label: 'السعر',
              numeric: true,
              sortValue: (_DemoProduct p) => p.price,
              cellBuilder: (BuildContext _, _DemoProduct p) =>
                  Text('${p.price} ج.م'),
            ),
            LxTableColumn<_DemoProduct>(
              key: 'stock',
              label: 'المخزون',
              sortValue: (_DemoProduct p) => p.stock,
              cellBuilder: (BuildContext _, _DemoProduct p) => LxStatusChip(
                label: '${p.stock} قطعة',
                tone: LxStatusTone.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        LxCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LxAdaptiveGrid(
                minItemWidth: 220,
                maxColumns: 3,
                children: <Widget>[
                  const LxCurrencyInput(label: 'المبلغ المدفوع'),
                  const LxPhoneInput(),
                  LxTimePickerField(
                    label: 'موعد التوصيل',
                    value: _deliveryTime,
                    onChanged: (TimeOfDay? t) =>
                        setState(() => _deliveryTime = t),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              LxAdaptiveGrid(
                minItemWidth: 220,
                maxColumns: 3,
                children: <Widget>[
                  LxDropdown<String>(
                    label: 'الفرع (بحث + 3D)',
                    value: _selectedBranch,
                    searchable: true,
                    clearable: true,
                    icon: Icons.store_rounded,
                    items: const <String>[
                      'الفرع الرئيسي',
                      'فرع المعادي',
                      'فرع التجمع',
                      'فرع الإسكندرية',
                    ],
                    onChanged: (String? v) =>
                        setState(() => _selectedBranch = v),
                  ),
                  LxMultiSelectDropdown<String>(
                    label: 'الأقسام المسموحة',
                    selectedValues: _selectedRoles,
                    icon: Icons.shield_outlined,
                    items: const <String>['مبيعات', 'مخزون', 'حسابات', 'توصيل'],
                    onChanged: (List<String> v) =>
                        setState(() => _selectedRoles = v),
                  ),
                  LxNumberStepperField(
                    label: 'الكمية الافتتاحية',
                    value: _stockStep,
                    unit: 'قطعة',
                    onChanged: (int v) => setState(() => _stockStep = v),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              LxSliderField(
                label: 'نسبة الخصم القصوى',
                value: _discountRate,
                min: 0,
                max: 50,
                unit: '%',
                onChanged: (double v) => setState(() => _discountRate = v),
              ),
              const SizedBox(height: 14),
              LxRangeSliderField(
                label: 'نطاق السعر',
                values: _priceRange,
                min: 0,
                max: 1000,
                unit: 'ج.م',
                onChanged: (RangeValues v) => setState(() => _priceRange = v),
              ),
              const SizedBox(height: 14),
              LxTagInput(
                label: 'الوسوم والتصنيفات',
                tags: _tags,
                suggestions: const <String>['جملة', 'أصلي', 'مستورد'],
                onChanged: (List<String> t) => setState(() => _tags = t),
              ),
              const SizedBox(height: 16),
              LxExpansionCard(
                title: 'إعدادات الطباعة والمزامنة',
                subtitle: 'اضغط للتوسيع وتعديل الإعدادات المتقدمة',
                icon: Icons.settings_suggest_rounded,
                trailing: const LxCopyBadge(value: 'ORD-2026-994'),
                child: LxLoadingOverlay(
                  loading: _savingOverlay,
                  label: 'جاري الحفظ...',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      LxFileUploadZone(
                        onTap: () =>
                            setState(() => _savingOverlay = !_savingOverlay),
                      ),
                      const SizedBox(height: 12),
                      LxAttachmentCard(
                        fileName: 'رخصة_السائق_2026.pdf',
                        fileSize: '1.4 MB',
                        progress: 0.72,
                        onPreview: () {},
                        onRemove: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChatSection() {
    return LxSplitView(
      master: LxCard(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: <Widget>[
            LxConversationTile(
              name: 'أحمد محمود (مندوب التوصيل)',
              lastMessage: 'وصلت أمام العميل الآن',
              time: '04:15 م',
              unreadCount: 2,
              isOnline: true,
              selected: true,
              onTap: () {},
            ),
            const SizedBox(height: 6),
            LxConversationTile(
              name: 'فريق المبيعات',
              lastMessage: 'تم تأكيد طلب الجملة',
              time: '02:40 م',
              isTyping: true,
              onTap: () {},
            ),
          ],
        ),
      ),
      detail: LxCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const LxChatDateDivider(label: 'اليوم'),
            LxChatBubble(
              message: '',
              isMe: false,
              senderName: 'أحمد محمود',
              showAvatar: true,
              timestamp: '04:08 م',
              attachment: LxVoiceMessageBubble(
                durationLabel: '0:24',
                isPlaying: _playingVoice,
                progress: 0.45,
                onTogglePlay: () =>
                    setState(() => _playingVoice = !_playingVoice),
              ),
            ),
            for (final msg in _messages)
              LxChatBubble(
                message: msg,
                isMe: true,
                timestamp: '04:12 م',
                attachment: const LxChatFileAttachment(
                  fileName: 'فاتورة_رقم_1042.pdf',
                  fileSize: '320 KB',
                  isMe: true,
                ),
              ),
            const SizedBox(height: 8),
            const LxTypingIndicator(label: 'جاري الكتابة'),
            const SizedBox(height: 10),
            LxQuickReplies(
              replies: const <String>[
                'تم الاستلام 👍',
                'سأصل خلال 5 دقائق',
                'برجاء إرسال الموقع',
              ],
              onSelected: (String r) => setState(() => _messages.add(r)),
            ),
            const SizedBox(height: 12),
            LxChatComposer(
              onAttachTap: () {},
              onEmojiTap: () {},
              onMicTap: () {},
              onSend: (String txt) => setState(() => _messages.add(txt)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliverySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LxMapOverlayScaffold(
          height: 260,
          map: ColoredBox(
            color: Theme.of(context).colorScheme.primary
                .withValues(alpha: 0.08),
            child: const Center(child: Icon(Icons.map_rounded, size: 72)),
          ),
          topStart: const LxMapStatusBanner(
            message: 'اضغط على الخريطة لإضافة رأس للمضلع',
          ),
          topEnd: const LxMapLegendPill(
            items: <LxMapLegendItem>[
              LxMapLegendItem(label: 'نقطة الانطلاق', color: Color(0xFF2563EB)),
              LxMapLegendItem(label: 'الوجهة', color: Color(0xFFF59E0B)),
              LxMapLegendItem(label: 'موقع السائق', color: Color(0xFF10B981)),
            ],
          ),
          bottomEnd: LxMapControlsDock(
            onZoomIn: () {},
            onZoomOut: () {},
            onLayersTap: () {},
            onLocateTap: () {},
            onRefreshTap: () {},
          ),
        ),
        const SizedBox(height: 16),
        LxDriverCard(
          name: 'كريم عبد الله',
          vehicleLabel: 'دراجة نارية • ق م 4521',
          rating: '4.9',
          etaLabel: 'يصل خلال 12 دقيقة',
          onChatTap: () {},
          onCallTap: () {},
        ),
        const SizedBox(height: 16),
        const LxCard(
          child: LxDeliveryTimeline(
            steps: <LxDeliveryStep>[
              LxDeliveryStep(
                title: 'تم استلام الطلب',
                time: '03:10 م',
                completed: true,
              ),
              LxDeliveryStep(
                title: 'السائق في الطريق إليك',
                subtitle: 'شارع فؤاد، الإسكندرية',
                time: '03:35 م',
                active: true,
              ),
              LxDeliveryStep(title: 'تم التسليم'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStoreSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const LxCard(
          child: LxCheckoutStepper(
            steps: <String>['السلة', 'العنوان', 'الدفع', 'التأكيد'],
            currentStep: 1,
          ),
        ),
        const SizedBox(height: 16),
        LxCategoryChipBar<String>(
          selected: _selectedCat,
          onSelected: (String c) => setState(() => _selectedCat = c),
          items: const <LxCategoryItem<String>>[
            LxCategoryItem<String>(value: 'all', label: 'الكل', count: '48'),
            LxCategoryItem<String>(
              value: 'pos',
              label: 'نقاط البيع',
              icon: Icons.point_of_sale_rounded,
              count: '12',
            ),
            LxCategoryItem<String>(
              value: 'offers',
              label: 'عروض خاصة',
              icon: Icons.local_offer_rounded,
              count: '6',
            ),
          ],
        ),
        const SizedBox(height: 14),
        LxPromoBanner(
          badge: 'عرض حصري',
          title: 'خصم 25% على باقات الأعمال',
          subtitle: 'استفد من أقوى عروض التجهيزات طوال الشهر.',
          ctaLabel: 'تسوق الآن',
          trailing: const LxCountdownBadge(
            duration: Duration(hours: 3, minutes: 45),
            label: 'ينتهي خلال',
          ),
          onCtaTap: () {},
        ),
        const SizedBox(height: 16),
        LxCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const LxSectionHeader(
                title: 'حالات التحميل والخطأ والاتصال والتوقيع ولقطة الشاشة',
                icon: Icons.screenshot_monitor_rounded,
              ),
              const SizedBox(height: 12),
              LxOfflineBanner(
                isOffline: _offline,
                onRetry: () => setState(() => _offline = false),
              ),
              const SizedBox(height: 12),
              const Wrap(
                spacing: 18,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  LxLoader(),
                  LxLoader(variant: LxLoaderVariant.pulseDots),
                  LxLoader(variant: LxLoaderVariant.ring3D),
                  LxLoader(variant: LxLoaderVariant.linear),
                  LxAvatarGroup(
                    names: <String>['أحمد', 'سارة', 'كريم', 'مصطفى', 'عمر'],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              LxCaptureArea(
                controller: _receiptCapture,
                padding: const EdgeInsets.all(14),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    LxText.subheading('إيصال رقم #1042'),
                    SizedBox(height: 6),
                    LxInfoRow(label: 'العميل', value: 'أحمد محمد'),
                    LxInfoRow(label: 'الإجمالي', value: '450 ج.م', bold: true),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  LxButton(
                    label: 'لقطة شاشة للواتساب',
                    icon: Icons.screenshot_rounded,
                    onPressed: () => showLxScreenshotShareSheet(
                      context: context,
                      controller: _receiptCapture,
                      onShareWhatsApp: (bytes) => showLxToast(
                        context: context,
                        position: LxToastPosition.topEnd,
                        message:
                            'جاهز للإرسال عبر واتساب (${(bytes.length / 1024).toStringAsFixed(1)} KB)',
                        tone: LxToastTone.success,
                      ),
                    ),
                  ),
                  LxButton(
                    label: _offline
                        ? 'إخفاء شريط الاتصال'
                        : 'معاينة انقطاع الإنترنت',
                    variant: LxButtonVariant.tonal,
                    onPressed: () => setState(() => _offline = !_offline),
                  ),
                  LxButton(
                    label: 'ملاحظة سريعة',
                    variant: LxButtonVariant.secondary,
                    onPressed: () => showLxPromptDialog(
                      context: context,
                      title: 'إضافة ملاحظة',
                      inputLabel: 'الملاحظة',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const LxReceiptCard(
                businessName: 'Logixa Car Care',
                subtitle: 'فرع الإسكندرية',
                receiptNumber: 'INV-2026-1042',
                dateLabel: '2026-12-24',
                customerName: 'أحمد محمد',
                lines: <LxReceiptLine>[
                  LxReceiptLine(
                    name: 'غسيل VIP',
                    quantity: '1',
                    total: '300 ج.م',
                  ),
                  LxReceiptLine(
                    name: 'تلميع داخلي',
                    quantity: '1',
                    total: '150 ج.م',
                  ),
                ],
                totalLabel: '450 ج.م',
                footerNote: 'شكراً لزيارتكم',
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  LxButton(
                    label: 'Toast نجاح',
                    size: LxButtonSize.small,
                    onPressed: () => LxToast.success(
                      context,
                      'تم حفظ الفاتورة وإرسالها بنجاح',
                      title: 'تمت العملية',
                    ),
                  ),
                  LxButton(
                    label: 'Toast خطأ',
                    size: LxButtonSize.small,
                    variant: LxButtonVariant.danger,
                    onPressed: () => LxToast.error(
                      context,
                      'تعذّر الاتصال بالخادم، حاول مجدداً',
                      title: 'خطأ في الاتصال',
                    ),
                  ),
                  LxButton(
                    label: 'Toast تحميل -> نجاح',
                    size: LxButtonSize.small,
                    variant: LxButtonVariant.tonal,
                    onPressed: () {
                      final handle = LxToast.loading(
                        context,
                        'جاري مزامنة الفواتير...',
                      );
                      Future<void>.delayed(const Duration(seconds: 2), () {
                        handle.update(
                          title: 'تمت المزامنة',
                          message: 'تم رفع جميع الفواتير بنجاح',
                          tone: LxToastTone.success,
                          duration: const Duration(seconds: 3),
                        );
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Center(
                child: LxPinPad(
                  title: 'رمز الكاشير',
                  onCompleted: (String pin) =>
                      LxToast.info(context, 'تم إدخال الرمز ($pin)'),
                ),
              ),
              const SizedBox(height: 14),
              LxSignaturePad(controller: _signature, height: 130),
              const SizedBox(height: 14),
              const LxListTile(
                title: 'إعدادات الطابعة الحرارية',
                subtitle: 'متصل • 80mm POS Printer',
                leadingIcon: Icons.print_rounded,
                badge: 'نشط',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LxAdaptiveGrid(
          minItemWidth: 260,
          maxColumns: 3,
          children: <Widget>[
            LxProductCard(
              title: 'جهاز نقاط بيع محمول Pro',
              subtitle: 'ضمان سنتين • شحن فوري',
              price: '4,200 ج.م',
              oldPrice: '5,000 ج.م',
              discountBadge: '-16%',
              rating: 4.8,
              isFavorite: _fav,
              quantity: _qty,
              onFavoriteTap: () => setState(() => _fav = !_fav),
              onQuantityChanged: (int q) => setState(() => _qty = q),
            ),
            LxCartSummaryCard(
              subtotal: '8,400 ج.م',
              discount: '-400 ج.م',
              deliveryFee: '50 ج.م',
              total: '8,050 ج.م',
              onCheckout: () => showLxToast(
                context: context,
                position: LxToastPosition.topEnd,
                message: 'تم تأكيد الطلب بنجاح',
                tone: LxToastTone.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        LxStickyFooterBar(
          floating: true,
          summaryTitle: 'إجمالي الفاتورة',
          summaryValue: '8,050 ج.م',
          actions: <Widget>[
            LxButton(
              label: 'تأكيد وإصدار',
              icon: Icons.check_rounded,
              onPressed: () {},
            ),
          ],
        ),
      ],
    );
  }
}
