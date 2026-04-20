import 'package:flutter/material.dart';

/// Mirrors CSS @keyframes slideInText:
///   0%  { opacity: 0; transform: translateX(-20px) scale(0.95) }
///   100%{ opacity: 1; transform: translateX(0)     scale(1) }
class SlideInTextWidget extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;

  const SlideInTextWidget({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 1000),
  });

  @override
  State<SlideInTextWidget> createState() => _SlideInTextWidgetState();
}

class _SlideInTextWidgetState extends State<SlideInTextWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    final curve = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutExpo);
    _opacity = Tween<double>(begin: 0, end: 1).animate(curve);
    _slide = Tween<Offset>(begin: const Offset(-0.15, 0), end: Offset.zero)
        .animate(curve);
    _scale = Tween<double>(begin: 0.95, end: 1.0).animate(curve);
    Future.delayed(widget.delay, () { if (mounted) _ctrl.forward(); });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _ctrl,
        builder: (_, child) => FadeTransition(
          opacity: _opacity,
          child: SlideTransition(
            position: _slide,
            child: ScaleTransition(scale: _scale, child: child),
          ),
        ),
        child: widget.child,
      );
}
