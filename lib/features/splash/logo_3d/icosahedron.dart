import 'dart:math' as math;
import 'package:vector_math/vector_math.dart' as vm;

/// Icosahedron geometry with midpoint subdivision.
///
/// detail = 0 → 12 vertices, 30 edges  (basic)
/// detail = 1 → 42 vertices, 120 edges (matches Three.js IcosahedronGeometry(r, 1))
///
/// Three.js original: new THREE.IcosahedronGeometry(radius, 1)
class IcosahedronGeometry {
  final List<vm.Vector3> vertices = [];
  List<List<int>> _faces = [];
  final List<List<int>> edges = [];

  IcosahedronGeometry(double radius, {int detail = 1}) {
    _buildBase(radius);
    for (int d = 0; d < detail; d++) {
      _subdivide(radius);
    }
    _buildEdges();
  }

  // ── Base icosahedron (12 verts, 20 faces) ──────────────────────────────────

  void _buildBase(double radius) {
    final double t = (1.0 + math.sqrt(5.0)) / 2.0;

    final rawVerts = [
      vm.Vector3(-1, t, 0),  vm.Vector3(1, t, 0),
      vm.Vector3(-1, -t, 0), vm.Vector3(1, -t, 0),
      vm.Vector3(0, -1, t),  vm.Vector3(0, 1, t),
      vm.Vector3(0, -1, -t), vm.Vector3(0, 1, -t),
      vm.Vector3(t, 0, -1),  vm.Vector3(t, 0, 1),
      vm.Vector3(-t, 0, -1), vm.Vector3(-t, 0, 1),
    ];

    for (final v in rawVerts) {
      v.normalize();
      v.scale(radius);
      vertices.add(v);
    }

    _faces = [
      [0, 11, 5], [0, 5, 1],  [0, 1, 7],  [0, 7, 10], [0, 10, 11],
      [1, 5, 9],  [5, 11, 4], [11, 10, 2],[10, 7, 6],  [7, 1, 8],
      [3, 9, 4],  [3, 4, 2],  [3, 2, 6],  [3, 6, 8],   [3, 8, 9],
      [4, 9, 5],  [2, 4, 11], [6, 2, 10], [8, 6, 7],   [9, 8, 1],
    ];
  }

  // ── Midpoint subdivision — projects midpoints back onto sphere ─────────────

  void _subdivide(double radius) {
    final Map<String, int> midCache = {};
    final List<List<int>> newFaces = [];

    int _getMid(int a, int b) {
      final key = a < b ? '$a-$b' : '$b-$a';
      if (midCache.containsKey(key)) return midCache[key]!;
      final vm.Vector3 mid = (vertices[a] + vertices[b]) * 0.5;
      mid.normalize();
      mid.scale(radius);
      final int idx = vertices.length;
      vertices.add(mid);
      midCache[key] = idx;
      return idx;
    }

    for (final face in _faces) {
      final int a = face[0], b = face[1], c = face[2];
      final int ab = _getMid(a, b);
      final int bc = _getMid(b, c);
      final int ca = _getMid(c, a);
      newFaces.add([a, ab, ca]);
      newFaces.add([b, bc, ab]);
      newFaces.add([c, ca, bc]);
      newFaces.add([ab, bc, ca]);
    }

    _faces = newFaces;
  }

  // ── Extract unique edges from face list ───────────────────────────────────

  void _buildEdges() {
    final Set<String> seen = {};
    for (final f in _faces) {
      _addEdge(seen, f[0], f[1]);
      _addEdge(seen, f[1], f[2]);
      _addEdge(seen, f[2], f[0]);
    }
  }

  void _addEdge(Set<String> seen, int a, int b) {
    final key = a < b ? '$a-$b' : '$b-$a';
    if (seen.add(key)) edges.add([a, b]);
  }
}
