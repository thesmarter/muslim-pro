import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// Horns-up crescent: the part of a disc left after removing an offset disc.
///
/// Sampled as a polygon (outer arc + inner arc between the two horn points).
/// An even-odd XOR of the two circles would be wrong here: it also fills
/// the part of the cutting circle that lies outside the outer disc.
Path crescentPath(double cx, double cy, double r) {
  final cutX = cx + 0.38 * r;
  final cutY = cy - 0.34 * r;
  final cutR = 0.82 * r;

  bool outside(Offset p, double x, double y, double rad) {
    final dx = p.dx - x;
    final dy = p.dy - y;
    return dx * dx + dy * dy >= rad * rad;
  }

  final outer = <Offset>[];
  final inner = <Offset>[];
  for (var deg = 0; deg < 360; deg += 2) {
    final a = deg * math.pi / 180;
    final p = Offset(cx + r * math.cos(a), cy + r * math.sin(a));
    if (outside(p, cutX, cutY, cutR)) {
      outer.add(p);
    }
    final q = Offset(cutX + cutR * math.cos(a), cutY + cutR * math.sin(a));
    // Inner boundary = arc of the cutting circle that lies INSIDE the outer disc.
    if (!outside(q, cx, cy, r)) {
      inner.add(q);
    }
  }

  // Walk the inner arc starting from whichever horn is next to the outer arc end.
  final walkForward = (outer.last - inner.first).distance <= (outer.last - inner.last).distance;
  final innerOrdered = walkForward ? inner : inner.reversed.toList();

  final path = Path()..moveTo(outer.first.dx, outer.first.dy);
  for (final point in outer.skip(1)) {
    path.lineTo(point.dx, point.dy);
  }
  for (final point in innerOrdered) {
    path.lineTo(point.dx, point.dy);
  }
  return path..close();
}

/// Dome profile. The width/height ratio is the whole point:
///
/// * [semicircle] H/W = 0.50 — a true half circle (kappa = 0.5523).
/// * [eggTop]     H/W = 0.59 — taller than a semicircle, sides stay steep
///   and the apex curvature tightens, i.e. the top of an egg. This is the
///   profile that reads as "oval but close to a half circle".
/// * [pointed]    H/W = 0.68 — soft-point onion dome.
///
/// The old flattened-ellipse profile (H/W = 0.25) is deliberately not
/// offered: it reads as a squashed oval, not a dome.
enum DomeStyle {
  semicircle(1.0),
  eggTop(1.18),
  pointed(1.36);

  /// Dome height as a multiple of the dome radius.
  DomeStyle(this.heightOverRadius);

  final double heightOverRadius;
}

/// Flat mosque skyline drawn in a 1000x880 viewBox (baseline y = 860).
///
/// All curves are cubic Beziers (`cubicTo`) built from the same constants
/// used for the approved mockups, so what was reviewed is what renders.
/// Windows/door use a pointed arch whose curve height is 0.72x its width
/// (a semicircle would be 0.50x), so openings are pointed, never ellipses.
class MosqueSilhouettePainter extends CustomPainter {
  const MosqueSilhouettePainter({
    required this.domeStyle,
    this.fillColor,
    this.fillGradient,
    this.finialColor,
    this.windowColor,
    this.doorColor,
    this.strokeColor,
    this.strokeWidth = 3.4,
    this.glowWindows = false,
  });

  final DomeStyle domeStyle;
  final Color? fillColor;

  /// Vertical gradient (viewBox top -> bottom) used instead of [fillColor].
  final List<Color>? fillGradient;
  final Color? finialColor;
  final Color? windowColor;
  final Color? doorColor;

  /// When set, the skyline is stroked (line-art mode) instead of only filled.
  final Color? strokeColor;

  /// Stroke width in viewBox units (scaled to the canvas).
  final double strokeWidth;
  final bool glowWindows;

  static const double viewBoxWidth = 1000;
  static const double viewBoxHeight = 880;
  static const double baseline = 860;

  double get _ratio => domeStyle.heightOverRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / viewBoxWidth;
    final scaleY = size.height / viewBoxHeight;
    final scale = scaleX < scaleY ? scaleX : scaleY;
    final ox = (size.width - viewBoxWidth * scale) / 2;
    final oy = size.height - viewBoxHeight * scale;

    canvas.save();
    canvas.translate(ox, oy);
    canvas.scale(scale);

    final main = _buildingPath();
    final fillMinarets = <Path>[
      for (final cx in const [118.0, 882.0]) ..._minaretFillPaths(cx),
    ];
    final outlineMinarets = <Path>[
      for (final cx in const [118.0, 882.0]) _minaretOutlinePath(cx),
    ];

    final fill = fillColor;
    if (fill != null || fillGradient != null) {
      final paint = Paint()..color = fill ?? fillGradient!.first;
      if (fillGradient != null) {
        paint.shader = ui.Gradient.linear(
          const Offset(0, 300),
          const Offset(0, baseline),
          fillGradient!,
        );
      }
      canvas.drawPath(main, paint);
      for (final path in fillMinarets) {
        canvas.drawPath(path, paint);
      }
    }

    final stroke = strokeColor;
    if (stroke != null) {
      // The canvas is scaled to the viewBox, so strokeWidth is in viewBox units.
      final paint = Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(main, paint);
      for (final path in outlineMinarets) {
        canvas.drawPath(path, paint);
      }
    }

    final windows = _windowPaths();
    final door = _archPath(500, baseline, 98, 188);
    if (glowWindows && windowColor != null) {
      final glow = Paint()
        ..color = windowColor!
        ..imageFilter = ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10);
      for (final path in windows) {
        canvas.drawPath(path, glow);
      }
      if (doorColor != null) {
        canvas.drawPath(
          door,
          Paint()
            ..color = doorColor!
            ..imageFilter = ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        );
      }
    }
    if (windowColor != null) {
      final paint = Paint()..color = windowColor!;
      for (final path in windows) {
        canvas.drawPath(path, paint);
      }
    } else if (stroke != null) {
      final paint = Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 0.7
        ..strokeJoin = StrokeJoin.round;
      for (final path in windows) {
        canvas.drawPath(path, paint);
      }
    }
    if (doorColor != null) {
      canvas.drawPath(door, Paint()..color = doorColor!);
    } else if (stroke != null) {
      canvas.drawPath(
        door,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth * 0.85
          ..strokeJoin = StrokeJoin.round,
      );
    }

    final finial = finialColor ?? fillColor ?? strokeColor;
    if (finial != null) {
      _drawFinials(canvas, Paint()..color = finial);
    }

    canvas.restore();
  }

  /// Main building outline: block + drum + small domes + central dome.
  Path _buildingPath() {
    final path = Path()
      ..moveTo(170, baseline)
      ..lineTo(170, 648);
    _dome(path, 252, 648, 52, 52 * _ratio);
    path
      ..lineTo(335, 648)
      ..lineTo(335, 566);
    _dome(path, 500, 566, 165, 165 * _ratio);
    path
      ..lineTo(665, 648)
      ..lineTo(696, 648);
    _dome(path, 748, 648, 52, 52 * _ratio);
    path
      ..lineTo(830, 648)
      ..lineTo(830, baseline)
      ..close();
    return path;
  }

  /// Appends a dome curve (base-left -> apex -> base-right) to [path].
  /// The current point must be the dome's base-left corner.
  void _dome(Path path, double cx, double base, double r, double h) {
    final (c1, c2) = switch (domeStyle) {
      DomeStyle.semicircle => (
        Offset(cx - r, base - 0.5523 * r),
        Offset(cx - 0.5523 * r, base - h),
      ),
      DomeStyle.eggTop => (
        Offset(cx - r, base - 0.74 * h),
        Offset(cx - 0.30 * r, base - h),
      ),
      DomeStyle.pointed => (
        Offset(cx - r, base - 0.88 * h),
        Offset(cx - 0.16 * r, base - 0.93 * h),
      ),
    };
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, cx, base - h);
    // Mirror of the left curve back down to the base-right corner.
    path.cubicTo(
      2 * cx - c2.dx,
      c2.dy,
      2 * cx - c1.dx,
      c1.dy,
      cx + r,
      base,
    );
  }

  /// Pointed-arch opening centred on [cx], base at [base].
  Path _archPath(double cx, double base, double w, double th) {
    final archH = 0.72 * w;
    final spring = base - (th - archH);
    final apexY = base - th;
    final path = Path()
      ..moveTo(cx - w / 2, base)
      ..lineTo(cx - w / 2, spring)
      ..cubicTo(
        cx - w / 2,
        spring - 0.55 * archH,
        cx - 0.20 * w,
        apexY + 0.04 * th,
        cx,
        apexY,
      )
      ..cubicTo(
        cx + 0.20 * w,
        apexY + 0.04 * th,
        cx + w / 2,
        spring - 0.55 * archH,
        cx + w / 2,
        spring,
      )
      ..lineTo(cx + w / 2, base)
      ..close();
    return path;
  }

  List<Path> _windowPaths() {
    return [
      for (final cx in const [430.0, 500.0, 570.0]) _archPath(cx, 636, 38, 56),
      for (final cx in const [238.0, 348.0, 652.0, 762.0]) _archPath(cx, 812, 52, 118),
    ];
  }

  List<Path> _minaretFillPaths(double cx) {
    Path polygon(List<Offset> points) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      return path..close();
    }

    return [
      polygon([
        Offset(cx - 23, baseline),
        Offset(cx - 23, 345),
        Offset(cx + 23, 345),
        Offset(cx + 23, baseline),
      ]),
      polygon([
        Offset(cx - 40, 452),
        Offset(cx + 40, 452),
        Offset(cx + 23, 492),
        Offset(cx - 23, 492),
      ]),
      polygon([
        Offset(cx - 40, 452),
        Offset(cx + 40, 452),
        Offset(cx + 40, 432),
        Offset(cx - 40, 432),
      ]),
      polygon([
        Offset(cx - 31, 345),
        Offset(cx + 31, 345),
        Offset(cx + 31, 330),
        Offset(cx - 31, 330),
      ]),
      polygon([Offset(cx - 31, 345), Offset(cx + 31, 345), Offset(cx, 232)]),
    ];
  }

  /// Single closed outline of a minaret (used for the stroke mode).
  Path _minaretOutlinePath(double cx) {
    final points = <Offset>[
      Offset(cx - 23, baseline),
      Offset(cx - 23, 480),
      Offset(cx - 42, 454),
      Offset(cx - 42, 430),
      Offset(cx - 26, 430),
      Offset(cx - 26, 354),
      Offset(cx - 33, 354),
      Offset(cx, 232),
      Offset(cx + 33, 354),
      Offset(cx + 26, 354),
      Offset(cx + 26, 430),
      Offset(cx + 42, 430),
      Offset(cx + 42, 454),
      Offset(cx + 23, 480),
      Offset(cx + 23, baseline),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  void _drawFinials(Canvas canvas, Paint paint) {
    final apexY = 566 - 165 * _ratio;
    final finials = <(double, double, double)>[
      (500, apexY, 30),
      (118, 232, 22),
      (882, 232, 22),
    ];
    for (final (cx, top, r) in finials) {
      // Stem + ball.
      canvas.drawRect(
        Rect.fromLTRB(cx - 3, top - 58, cx + 3, top + 2),
        paint,
      );
      canvas.drawCircle(Offset(cx, top - 66), 9, paint);
      // Crescent (horns up) — works on any background.
      canvas.drawPath(crescentPath(cx, top - 104, r), paint);
    }
  }

  @override
  bool shouldRepaint(covariant MosqueSilhouettePainter oldDelegate) {
    return oldDelegate.domeStyle != domeStyle ||
        oldDelegate.fillColor != fillColor ||
        !listEquals(oldDelegate.fillGradient, fillGradient) ||
        oldDelegate.finialColor != finialColor ||
        oldDelegate.windowColor != windowColor ||
        oldDelegate.doorColor != doorColor ||
        oldDelegate.strokeColor != strokeColor ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.glowWindows != glowWindows;
  }
}
