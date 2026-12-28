import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/responsive/lx_responsive.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Opens a responsive modal surface: a rounded bottom sheet on mobile devices
/// and a centered 3D dialog on tablet/desktop screens.
Future<T?> showLxAdaptiveSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  String? subtitle,
  List<Widget> actions = const <Widget>[],
  double desktopMaxWidth = 560,
}) {
  final tokens = LxTokens.of(context);
  final palette = tokens.palette;
  final isMobile = LxResponsive.isMobile(context);

  if (isMobile) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return Directionality(
          textDirection: tokens.textDirection,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.88,
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
            ),
            decoration: BoxDecoration(
              gradient: palette.surface3DGradient,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border.all(color: palette.border),
              boxShadow: tokens.floatingShadows,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: 10),
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: palette.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                _SheetHeader(
                  title: title,
                  subtitle: subtitle,
                  tokens: tokens,
                  onClose: () => Navigator.of(sheetContext).pop(),
                ),
                Divider(color: palette.border, height: 1),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: builder(sheetContext),
                  ),
                ),
                if (actions.isNotEmpty) ...<Widget>[
                  Divider(color: palette.border, height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 10,
                      runSpacing: 8,
                      children: actions,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  return showDialog<T>(
    context: context,
    builder: (BuildContext dialogContext) {
      return Directionality(
        textDirection: tokens.textDirection,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: desktopMaxWidth,
              maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.86,
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: palette.surface3DGradient,
                borderRadius: BorderRadius.circular(tokens.radius + 4),
                border: Border.all(color: palette.border),
                boxShadow: tokens.floatingShadows,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _SheetHeader(
                    title: title,
                    subtitle: subtitle,
                    tokens: tokens,
                    onClose: () => Navigator.of(dialogContext).pop(),
                  ),
                  Divider(color: palette.border, height: 1),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(22),
                      child: builder(dialogContext),
                    ),
                  ),
                  if (actions.isNotEmpty) ...<Widget>[
                    Divider(color: palette.border, height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 14, 22, 16),
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 10,
                        runSpacing: 8,
                        children: actions,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({
    required this.title,
    required this.subtitle,
    required this.tokens,
    required this.onClose,
  });

  final String title;
  final String? subtitle;
  final LxTokens tokens;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: tokens.heading),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: tokens.caption),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: onClose,
            icon: Icon(
              Icons.close_rounded,
              size: 20,
              color: tokens.palette.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
