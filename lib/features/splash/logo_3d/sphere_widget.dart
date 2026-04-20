import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'sphere_painter.dart';
import 'icosahedron.dart';

/// Stateful widget that drives the geodesic sphere animation via a [Ticker].
///
/// Geometry is built ONCE in initState (42 verts, 120 edges) and reused
/// every frame — the painter only transforms and projects, never rebuilds.
///
/// Matches the Three.js animate() loop:
///   mainGroup.rotation.y += 0.002   →   rotY += 0.002 * 60 * dt
///   mainGroup.rotation.x += 0.001   →   rotX += 0.001 * 60 * dt
///   sceneGroup lerps at 0.05 factor per frame
class GeodesicSphereWidget extends StatefulWidget {
  final double size;
  const GeodesicSphereWidget({super.key, required this.size});

  @override
  State<GeodesicSphereWidget> createState() => _GeodesicSphereWidgetState();
}

class _GeodesicSphereWidgetState extends State<GeodesicSphereWidget>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  Duration? _last;

  // Geometry cached here — never rebuilt during animation
  late final IcosahedronGeometry _geo;

  double _rotY = 0.0;
  double _rotX = 0.0;
  double _sceneRotY = 0.0;
  double _sceneRotX = 0.0;
  double _targetSceneRotY = 0.0;
  double _targetSceneRotX = 0.0;
  double _elapsed = 0.0;
  double _glowPulse = 0.0;

  @override
  void initState() {
    super.initState();
    // Build geometry once: detail=1 → 42 vertices, 120 edges
    _geo = IcosahedronGeometry(1.25, detail: 1);
    _ticker = createTicker(_tick)..start();
  }

  void _tick(Duration ts) {
    final double dt = _last == null
        ? 0.016
        : (ts - _last!).inMicroseconds / 1e6;
    _last = ts;

    setState(() {
      _elapsed   = ts.inMicroseconds / 1e6;
      _rotY     += 0.002 * 60 * dt;
      _rotX     += 0.001 * 60 * dt;
      _sceneRotY += 0.05 * (_targetSceneRotY - _sceneRotY);
      _sceneRotX += 0.05 * (_targetSceneRotX - _sceneRotX);
      _glowPulse  = math.sin(_elapsed * 0.5) * 0.5 + 0.5;
    });
  }

  void _onPointer(Offset local) {
    _targetSceneRotY = ((local.dx / widget.size) * 2 - 1) * 0.5;
    _targetSceneRotX = ((local.dy / widget.size) * 2 - 1) * 0.5;
  }

  void _onPointerExit() {
    _targetSceneRotY = 0;
    _targetSceneRotX = 0;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      onHover: (e) => _onPointer(e.localPosition),
      onExit: (_) => _onPointerExit(),
      child: GestureDetector(
        onPanUpdate: (d) => _onPointer(d.localPosition),
        onPanEnd: (_) => _onPointerExit(),
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: Sphere3DPainter(
                geo: _geo,
                rotY: _rotY,
                rotX: _rotX,
                sceneRotY: _sceneRotY,
                sceneRotX: _sceneRotX,
                elapsed: _elapsed,
                glowPulse: _glowPulse,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
