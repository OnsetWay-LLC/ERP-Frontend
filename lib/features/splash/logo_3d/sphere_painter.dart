// ignore_for_file: deprecated_member_use

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math.dart' as vm;
import 'icosahedron.dart';

class _C {
  static const Color navyBlue = Color(0xFF02253D);
  static const Color midBlue = Color(0xFF49769F);
  static const Color iceBlue = Color(0xFF7BBDE8);
  static const Color iceWhite = Color(0xFFDDF0FF);
  static const Color beige = Color(0xFFC2B2A3);
}

/// CustomPainter — animated geodesic sphere.
/// Geometry (42 verts, 120 edges) is pre-built and passed from the widget state.
class Sphere3DPainter extends CustomPainter {
  final IcosahedronGeometry geo;
  final double rotY;
  final double rotX;
  final double sceneRotY;
  final double sceneRotX;
  final double elapsed;
  final double glowPulse;

  const Sphere3DPainter({
    required this.geo,
    required this.rotY,
    required this.rotX,
    required this.sceneRotY,
    required this.sceneRotX,
    required this.elapsed,
    required this.glowPulse,
  });

  // ── 3D transforms ──────────────────────────────────────────────────────────

  vm.Vector3 _ry(vm.Vector3 v, double a) {
    final c = math.cos(a), s = math.sin(a);
    return vm.Vector3(v.x * c + v.z * s, v.y, -v.x * s + v.z * c);
  }

  vm.Vector3 _rx(vm.Vector3 v, double a) {
    final c = math.cos(a), s = math.sin(a);
    return vm.Vector3(v.x, v.y * c - v.z * s, v.y * s + v.z * c);
  }

  /// Perspective projection — PerspectiveCamera(45°) at z = 4.5
  Offset _project(vm.Vector3 v, double scale, Offset center) {
    const double fov = 4.5;
    final double z = v.z + fov;
    if (z < 0.01) return center;
    final double p = fov / z;
    return Offset(center.dx + v.x * p * scale, center.dy - v.y * p * scale);
  }

  // ── Main paint ─────────────────────────────────────────────────────────────

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final double scale = size.width * 0.40;
    const double radius = 1.25;

    // Transform vertices this frame
    final List<vm.Vector3> world = geo.vertices.map((v) {
      var p = _rx(v, rotX);
      p = _ry(p, rotY);
      p = _rx(p, sceneRotX);
      p = _ry(p, sceneRotY);
      return p;
    }).toList();

    final List<Offset> screen = world
        .map((v) => _project(v, scale, center))
        .toList();

    _drawCorona(canvas, center, size);
    _drawEdges(canvas, screen, world, radius);
    _drawNodes(canvas, screen, world, radius);
  }

  // ── Outer corona — two-layer radial glow, pulsing ─────────────────────────

  void _drawCorona(Canvas canvas, Offset center, Size size) {
    // Layer 1: wide soft haze
    final double r1 = size.width * 0.46 * (0.92 + glowPulse * 0.16);
    canvas.drawCircle(
      center,
      r1,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _C.iceBlue.withOpacity(0.09 + glowPulse * 0.06),
            _C.navyBlue.withOpacity(0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r1)),
    );

    // Layer 2: tight bright core
    final double r2 = size.width * 0.28 * (0.95 + glowPulse * 0.10);
    canvas.drawCircle(
      center,
      r2,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _C.iceBlue.withOpacity(0.14 + glowPulse * 0.08),
            _C.iceBlue.withOpacity(0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r2)),
    );
  }

  // ── Edges ─────────────────────────────────────────────────────────────────

  void _drawEdges(
    Canvas canvas,
    List<Offset> screen,
    List<vm.Vector3> world,
    double radius,
  ) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (final e in geo.edges) {
      final int i = e[0], j = e[1];
      final double zAvg = (world[i].z + world[j].z) / 2;
      final double zF = ((zAvg + radius) / (radius * 2)).clamp(0.0, 1.0);

      // Back edges: dim midBlue; front edges: bright iceBlue
      // Extra brightness boost at extreme front (zF > 0.85)
      final double opacity = zF > 0.85
          ? 0.65 + (zF - 0.85) * 2.0
          : 0.18 + zF * 0.55;

      paint.color = Color.lerp(
        _C.midBlue.withOpacity(0.18),
        _C.iceWhite.withOpacity(opacity.clamp(0.0, 1.0)),
        zF,
      )!;

      canvas.drawLine(screen[i], screen[j], paint);
    }
  }

  // ── Nodes ─────────────────────────────────────────────────────────────────

  void _drawNodes(
    Canvas canvas,
    List<Offset> screen,
    List<vm.Vector3> world,
    double radius,
  ) {
    // Painter's algorithm: back-to-front
    final indices = List.generate(geo.vertices.length, (i) => i)
      ..sort((a, b) => world[a].z.compareTo(world[b].z));

    for (final i in indices) {
      final double zF = ((world[i].z + radius) / (radius * 2)).clamp(0.0, 1.0);

      // Per-vertex pulse — matches Three.js: sin(elapsed * 2 + i) * 0.5 + 0.5
      final double pulse = math.sin(elapsed * 2.0 + i * 0.7) * 0.5 + 0.5;

      // Node base radius: small back, larger front
      final double nr = 1.5 + zF * 2.2;

      // Color: beige (back) → iceBlue (mid) → iceWhite (brightest front)
      final Color base = zF > 0.75
          ? Color.lerp(_C.iceBlue, _C.iceWhite, (zF - 0.75) / 0.25)!
          : Color.lerp(_C.beige.withOpacity(0.6), _C.iceBlue, zF / 0.75)!;

      if (zF > 0.55) {
        final double gi = (pulse * 1.6).clamp(0.0, 1.6);

        // ── Outer halo (3-step glow for extra drama) ──
        if (gi > 0.2) {
          // Widest, faintest ring
          canvas.drawCircle(
            screen[i],
            nr * 5.0 + gi * 2.5,
            Paint()
              ..color = _C.iceBlue.withOpacity((0.06 * gi).clamp(0, 0.2))
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0),
          );
          // Mid ring
          canvas.drawCircle(
            screen[i],
            nr * 3.0 + gi * 1.5,
            Paint()
              ..color = _C.iceBlue.withOpacity((0.14 * gi).clamp(0, 0.35))
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
          );
        }

        // ── Filled node — gets whiter as it glows ──
        final Color fillColor = Color.lerp(
          base,
          const Color(0xFFFFFFFF),
          (gi * 0.5).clamp(0, 1),
        )!;
        canvas.drawCircle(
          screen[i],
          nr + gi * 0.6,
          Paint()
            ..color = fillColor
            ..style = PaintingStyle.fill
            ..isAntiAlias = true,
        );
      } else {
        // Back nodes: small, flat, dim — no glow
        canvas.drawCircle(
          screen[i],
          nr * 0.8,
          Paint()
            ..color = base
            ..style = PaintingStyle.fill
            ..isAntiAlias = true,
        );
      }

      // ── Specular highlight — metallic sheen ──
      // (metalness: 0.9, roughness: 0.1 → tight bright spot upper-left)
      if (zF > 0.3) {
        canvas.drawCircle(
          Offset(screen[i].dx - nr * 0.28, screen[i].dy - nr * 0.28),
          nr * 0.42 * zF,
          Paint()
            ..color = Colors.white.withOpacity(0.60 * zF)
            ..style = PaintingStyle.fill
            ..isAntiAlias = true,
        );
      }
    }
  }

  @override
  bool shouldRepaint(Sphere3DPainter old) => true;
}
