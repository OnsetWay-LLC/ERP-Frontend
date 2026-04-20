// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

/// Mirrors CSS @keyframes pulseTravel:
///   0%  { left: -30%; opacity: 0 }
///   30% { opacity: 1 }
///   70% { opacity: 1 }
///   100%{ left: 100%; opacity: 0 }
/// (3s ease-in-out, repeating, starts 1.5s after load)
///
/// Renders a gradient light streak that travels across the divider line.
class PulseTravelWidget extends StatefulWidget {
  const PulseTravelWidget({super.key});

  @override
  State<PulseTravelWidget> createState() => _PulseTravelWidgetState();
}

class _PulseTravelWidgetState extends State<PulseTravelWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _position; // -0.3 → 1.3 (overshoot both edges)
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _position = Tween<double>(begin: -0.3, end: 1.3).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );

    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 30),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
    ]).animate(_ctrl);

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) _ctrl.repeat();
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final double totalWidth = constraints.maxWidth;
      const double pulseWidth = 80.0;

      return AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) {
          final double left = _position.value * totalWidth - pulseWidth / 2;
          return SizedBox(
            height: 5,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: left,
                  top: -2,
                  child: Opacity(
                    opacity: _opacity.value.clamp(0.0, 1.0),
                    child: Container(
                      width: pulseWidth,
                      height: 5,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Colors.transparent,
                            Color(0xFF7BBDE8), // iceBlue
                            Colors.white,
                            Color(0xFF7BBDE8),
                            Colors.transparent,
                          ],
                          stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF7BBDE8).withOpacity(0.8),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }
}
