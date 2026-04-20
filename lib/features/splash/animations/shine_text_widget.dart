import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';

/// Renders the "OW" text with a clean gradient fill and an optional shimmer.
///
/// WHY not ShaderMask:
///   ShaderMask renders the child into an offscreen layer then blends it.
///   Anti-aliasing fringe on the text bleeds outside the glyph boundary and
///   creates a glowing halo effect — exactly what the user reported.
///
/// THE FIX:
///   TextStyle.foreground = Paint()..shader  paints each glyph stroke
///   DIRECTLY with the gradient — no offscreen layer, no fringe, no halo.
///   This is the Flutter-canonical way to draw gradient text.
///
/// Note: When `foreground` is set, `color` MUST be null/absent in the style.
///       That is why we build the TextStyle from scratch here, not via copyWith.
class ShineTextWidget extends StatefulWidget {
  /// Font size for the "OW" text (caller sets this for layout flexibility).
  final double fontSize;

  const ShineTextWidget({super.key, this.fontSize = 148});

  @override
  State<ShineTextWidget> createState() => _ShineTextWidgetState();
}

class _ShineTextWidgetState extends State<ShineTextWidget> {
  late Ticker _ticker;
  double _t = 0.0;

  // Color constants — original HTML palette
  static const Color _white = Colors.white;
  static const Color _iceBlue = Color(0xFF7BBDE8);

  @override
  void initState() {
    super.initState();
    _ticker = Ticker((elapsed) {
      if (mounted) {
        setState(() => _t = (elapsed.inMilliseconds / 6000.0) % 1.0);
      }
    });
    // 2 s delay before first shine (matches CSS animation-delay: 2s)
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) _ticker.start();
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Gradient bounds: cover the full text widget area.
        // Using maxWidth for horizontal extent; height estimated from font size.
        final double w = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : widget.fontSize * 2.2;
        final double h = widget.fontSize * 1.35;
        final Rect bounds = Rect.fromLTWH(0, 0, w, h);

        final double pos = _t * 3.0 - 0.5;
        final bool shineVisible = pos > -0.05 && pos < 1.05;

        // ── Build gradient paint ─────────────────────────────────────────────
        final Paint fg = Paint();

        if (!shineVisible) {
          // Static base: white (top-left) → iceBlue (bottom-right)
          // Matches the HTML original exactly (image_2 shows this look)
          fg.shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_white, _iceBlue],
            stops: [0.0, 1.0],
          ).createShader(bounds);
        } else {
          // Animated shimmer: white band sweeping left → right across iceBlue
          final double p = pos.clamp(0.0, 1.0);
          final double p0 = (p - 0.20).clamp(0.0, 1.0);
          final double p1 = (p - 0.05).clamp(0.0, 1.0);
          final double p2 = (p + 0.05).clamp(0.0, 1.0);
          final double p3 = (p + 0.20).clamp(0.0, 1.0);

          fg.shader = LinearGradient(
            colors: const [
              _iceBlue, // stop 0.0 — far left
              _iceBlue, // stop p0  — pre-shine
              _white, // stop p1  — peak left
              _white, // stop p2  — peak right
              _iceBlue, // stop p3  — post-shine
              _iceBlue, // stop 1.0 — far right
            ],
            stops: [0.0, p0, p1, p2, p3, 1.0],
          ).createShader(bounds);
        }

        // ── Build TextStyle with foreground (NO color, NO shadows) ───────────
        // We build from scratch — NOT copyWith — to guarantee color is absent.
        // Flutter throws if both `color` and `foreground` are non-null.
        final TextStyle style = GoogleFonts.dancingScript(
          fontSize: widget.fontSize,
          fontWeight: FontWeight.w700,
          foreground: fg,
          // color:   intentionally absent — foreground replaces it
          // shadows: intentionally absent — they cause halo with srcIn
        );

        return Text('OW', style: style);
      },
    );
  }
}
