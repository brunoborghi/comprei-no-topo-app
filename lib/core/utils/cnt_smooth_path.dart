import 'dart:ui';

/// Curva suave que passa por todos os [points]. Só para desenho: entre dois
/// pontos ela pode sair um pouco do intervalo deles.
Path smoothPath(List<Offset> points) {
  final path = Path();
  if (points.isEmpty) return path;
  path.moveTo(points.first.dx, points.first.dy);
  for (var i = 0; i < points.length - 1; i++) {
    final from = points[i], to = points[i + 1];
    final before = i == 0 ? from : points[i - 1];
    final after = i + 2 < points.length ? points[i + 2] : to;
    final a = from + (to - before) / 6, b = to - (after - from) / 6;
    path.cubicTo(a.dx, a.dy, b.dx, b.dy, to.dx, to.dy);
  }
  return path;
}
