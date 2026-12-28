/// Public API stability policy for `logixa_design_system`.
///
/// Since 1.0.0 every exported symbol is covered by Semantic Versioning. This
/// file documents the contract in code so tools (and humans) can import the
/// rules instead of relying on prose in the README.
library;

/// Stability level of a public declaration.
enum LxApiStability {
  /// Frozen: breaking changes require a major version bump.
  stable,

  /// May gain optional members or new values, but existing members stay.
  evolutionary,

  /// Preview: may change or be removed in a minor release.
  experimental,

  /// Kept for compatibility; migrate to the replacement before removal.
  deprecated,
}

/// Machine-readable record describing one public API family.
class LxApiSurface {
  const LxApiSurface({
    required this.name,
    required this.stability,
    this.since = '1.0.0',
    this.note,
  });

  final String name;
  final LxApiStability stability;
  final String since;
  final String? note;
}

/// The frozen 1.0.0 public API surface.
///
/// Any addition to this list is a minor release; any change to an existing
/// entry's stability backwards (e.g. `stable` -> `experimental`) is a major
/// release. Nullable/optional parameters may be added to `stable` families.
abstract final class LxPublicApi {
  /// Current API version mirrored by `pubspec.yaml`.
  static const String apiVersion = '1.0.0';

  /// Families considered stable and frozen at 1.0.0.
  static const List<LxApiSurface> surfaces = <LxApiSurface>[
    LxApiSurface(
      name: 'LxTokens / LxPalette / LxFoundationTokens',
      stability: LxApiStability.stable,
    ),
    LxApiSurface(
      name: 'LxThemeController / LxThemeScope / LxTheme',
      stability: LxApiStability.stable,
    ),
    LxApiSurface(
      name: 'LxTokenDocument / universal token adapters',
      stability: LxApiStability.stable,
    ),
    LxApiSurface(
      name: 'LxResponsive / LxBreakpoints / LxAdaptiveGrid',
      stability: LxApiStability.stable,
    ),
    LxApiSurface(
      name: 'LxAdaptivePolicy / LxAdaptiveScope',
      stability: LxApiStability.stable,
    ),
    LxApiSurface(
      name: 'Core widgets (LxButton, LxInput, LxCard, LxDropdown, ...)',
      stability: LxApiStability.stable,
    ),
    LxApiSurface(
      name: 'Shells & navigation (LxShell, LxSidebar, LxNavbar, ...)',
      stability: LxApiStability.stable,
    ),
    LxApiSurface(
      name: 'Data & ERP (LxEnterpriseTable, LxKanbanBoard, LxTreeView, ...)',
      stability: LxApiStability.stable,
    ),
    LxApiSurface(
      name: 'Charts (10 families)',
      stability: LxApiStability.stable,
    ),
    LxApiSurface(
      name: 'Motion engine & choreography',
      stability: LxApiStability.stable,
    ),
    LxApiSurface(
      name: 'Visual engine & material presets',
      stability: LxApiStability.stable,
    ),
    LxApiSurface(
      name: 'Domain modules (chat, commerce, maps, auth, media, ...)',
      stability: LxApiStability.stable,
    ),
    LxApiSurface(name: 'LxThemeStudio', stability: LxApiStability.stable),
    LxApiSurface(
      name: 'True 3D scene renderer',
      stability: LxApiStability.experimental,
      note: 'Not part of 1.0.0.',
    ),
  ];

  /// Returns the stability of a family by name, or null when unknown.
  static LxApiStability? stabilityOf(String familyName) {
    for (final surface in surfaces) {
      if (surface.name == familyName) return surface.stability;
    }
    return null;
  }
}
