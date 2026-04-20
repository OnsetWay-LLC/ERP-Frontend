import 'package:flutter/material.dart';

/// Mirrors CSS @keyframes drawLine:
///   0%  { width: 0%;   opacity: 0 }
///   100%{ width: 100%; opacity: 1 }
///
/// Wraps its [child] (the pulse-travel bar) inside the animated container.
class DrawLineWidget extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;

  const DrawLineWidget({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 1000),
  });

  @override
  State<DrawLineWidget> createState() => _DrawLineWidgetState();
}

class _DrawLineWidgetState extends State<DrawLineWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _progress = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutExpo),
    );
    Future.delayed(widget.delay, () { if (mounted) _ctrl.forward(); });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      builder: (_, child) => ClipRect(
        child: Align(
          alignment: Alignment.centerLeft,
          widthFactor: _progress.value,
          child: child,
        ),
      ),
      child: Container(
        height: 1,
        width: 280,
        margin: const EdgeInsets.symmetric(vertical: 5),
        color: const Color(0x33C2B2A3), // beige 20%
        child: widget.child,
      ),
    );
  }
}
