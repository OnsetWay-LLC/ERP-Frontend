import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'logo_3d/sphere_widget.dart';
import 'logo_text/text_section.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// OnsetWaySmartLogo — Animated 3D Logo Splash Screen
///
/// Flutter/Dart conversion of the HTML + Three.js logo.
/// Works on Android, iOS, Windows, macOS, Linux, Web.
class OnsetWaySmartLogo extends StatefulWidget {
  const OnsetWaySmartLogo({super.key});

  @override
  State<OnsetWaySmartLogo> createState() => _OnsetWaySmartLogoState();
}

class _OnsetWaySmartLogoState extends State<OnsetWaySmartLogo>
    with TickerProviderStateMixin {
  double _tiltX = 0.0;
  double _tiltY = 0.0;
  double _targetX = 0.0;
  double _targetY = 0.0;
  static const double _maxTilt = 8.0;

  StreamSubscription<GyroscopeEvent>? _gyroSub;
  late Ticker _lerpTicker;

  @override
  void initState() {
    super.initState();
    _lerpTicker = createTicker((_) {
      if (!mounted) return;
      setState(() {
        _tiltX += (_targetX - _tiltX) * 0.05;
        _tiltY += (_targetY - _tiltY) * 0.05;
      });
    })..start();
    _initGyroscope();
  }

  void _initGyroscope() {
    try {
      _gyroSub = gyroscopeEventStream().listen(
        (GyroscopeEvent e) {
          if (!mounted) return;
          _targetX = (-e.y * 3.0).clamp(-_maxTilt, _maxTilt);
          _targetY = (e.x * 3.0).clamp(-_maxTilt, _maxTilt);
        },
        onError: (_) {},
        cancelOnError: false,
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _gyroSub?.cancel();
    _lerpTicker.dispose();
    super.dispose();
  }

  void _onPointerMove(PointerMoveEvent e, BoxConstraints constraints) {
    if (constraints.maxWidth == 0 || constraints.maxHeight == 0) return;
    final dx = (e.localPosition.dx / constraints.maxWidth - 0.5) * 2;
    final dy = (e.localPosition.dy / constraints.maxHeight - 0.5) * 2;
    _targetY = (dx * _maxTilt * 0.7).clamp(-_maxTilt, _maxTilt);
    _targetX = (-dy * _maxTilt * 0.7).clamp(-_maxTilt, _maxTilt);
  }

  void _onPointerExit() {
    _targetX = 0;
    _targetY = 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 1, 39, 77),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: [
              Color(0xFF0A4174),
              Color(0xFF02253D),
              Color.fromARGB(255, 0, 41, 82),
            ],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Listener(
              onPointerMove: (e) => _onPointerMove(e, constraints),
              onPointerUp: (_) => _onPointerExit(),
              onPointerCancel: (_) => _onPointerExit(),
              child: Center(child: _buildCard(constraints)),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCard(BoxConstraints constraints) {
    final bool isWide = constraints.maxWidth >= 600;
    const double toRad = 0.017453293;
    const double borderRadius = 28.0;

    final double sphereSize = isWide ? 320.0 : 275.0;

    final Widget content = isWide
        ? Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GeodesicSphereWidget(size: sphereSize),
              const SizedBox(width: 50),
              const LogoTextSection(),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GeodesicSphereWidget(size: sphereSize),
              const SizedBox(height: 24),
              const LogoTextSection(),
            ],
          );

    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0008)
        ..rotateX(_tiltX * toRad)
        ..rotateY(_tiltY * toRad),
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xCC0D3D6B), // lighter midnight-blue 80% — "أتح"
              Color(0xAA082F55), // medium navy 67%
            ],
          ),
          boxShadow: const [
            // Main shadow — deep & wide
            BoxShadow(
              color: Color(0xBB000000),
              blurRadius: 80,
              offset: Offset(0, 35),
            ),
            // Subtle iceBlue rim-light from below (creative depth)
            BoxShadow(
              color: Color(0x1A7BBDE8),
              blurRadius: 60,
              offset: Offset(0, -8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 70 : 30,
                vertical: isWide ? 56 : 38,
              ),
              child: content,
            ),
            // Border with SweepGradient (iceBlue top-left → dark bottom-right)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _GlassBorderPainter(radius: borderRadius),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Glass border: SweepGradient iceBlue → dark ───────────────────────────────
class _GlassBorderPainter extends CustomPainter {
  final double radius;
  const _GlassBorderPainter({required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rRect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    final shader = SweepGradient(
      center: Alignment.center,
      startAngle: -math.pi / 2,
      endAngle: 3 * math.pi / 2,
      colors: const [
        Color(0x2E7BBDE8), // top      — iceBlue 18%
        Color(0x157BBDE8), // right    — iceBlue 8%
        Color(0x88000000), // bottom   — black 53%
        Color(0x88000000), // left-bot — black 53%
        Color(0x2E7BBDE8), // top wrap — iceBlue 18%
      ],
      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
    ).createShader(rect);

    canvas.drawRRect(
      rRect,
      Paint()
        ..shader = shader
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(_GlassBorderPainter old) => old.radius != radius;
}
