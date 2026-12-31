import 'package:material_ui/material_ui.dart';

import '../theme/switch_control_theme.dart';

/// Rounded SwitchControl surface card with subtle navy shadow and optional tap feedback.
class ScCard extends StatefulWidget {
  const ScCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.semanticLabel,
    this.semanticHint,
    this.selected = false,
    this.highContrast = false,
    this.reduceMotion = false,
    this.borderRadius = SwitchControlTheme.radiusLg,
    this.backgroundColor,
    this.borderColor,
    this.gradient,
    this.shadows,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final String? semanticHint;
  final bool selected;
  final bool highContrast;
  final bool reduceMotion;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final Gradient? gradient;
  final List<BoxShadow>? shadows;

  @override
  State<ScCard> createState() => _ScCardState();
}

class _ScCardState extends State<ScCard> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.scColors;
    final disableAnim =
        widget.reduceMotion || MediaQuery.disableAnimationsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(widget.borderRadius);

    final effectiveBorder = widget.borderColor ??
        (widget.selected
            ? c.purple
            : (_hovered && widget.onTap != null
                ? c.purple.withValues(alpha: 0.45)
                : c.border));

    final effectiveShadows = widget.shadows ??
        (isDark && !widget.selected
            ? const <BoxShadow>[]
            : (widget.selected ? c.purpleGlow : c.softShadow));

    final cardBody = AnimatedContainer(
      duration: disableAnim ? Duration.zero : SwitchControlTheme.fastMotion,
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: widget.gradient == null
            ? (widget.backgroundColor ?? c.surfaceCard)
            : null,
        gradient: widget.gradient,
        borderRadius: radius,
        border: widget.gradient != null && !widget.highContrast
            ? null
            : Border.all(
                color: effectiveBorder,
                width: widget.selected
                    ? 2.2
                    : (widget.highContrast ? 1.8 : 1.0),
              ),
        boxShadow: effectiveShadows,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: widget.onTap == null
            ? Padding(padding: widget.padding, child: widget.child)
            : InkWell(
                onTap: widget.onTap,
                onHover: (value) => setState(() => _hovered = value),
                onHighlightChanged: (value) => setState(() => _pressed = value),
                borderRadius: radius,
                splashColor: c.purple.withValues(alpha: 0.12),
                highlightColor: c.purple.withValues(alpha: 0.06),
                child: Padding(padding: widget.padding, child: widget.child),
              ),
      ),
    );

    final animated = AnimatedScale(
      scale: _pressed && !disableAnim ? 0.985 : 1.0,
      duration: disableAnim ? Duration.zero : const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: cardBody,
    );

    if (widget.semanticLabel != null || widget.onTap != null) {
      return Semantics(
        button: widget.onTap != null,
        selected: widget.selected,
        label: widget.semanticLabel,
        hint: widget.semanticHint,
        child: animated,
      );
    }
    return animated;
  }
}
