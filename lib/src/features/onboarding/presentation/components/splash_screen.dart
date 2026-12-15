import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/features/onboarding/presentation/components/mosque_silhouette_painter.dart';

/// Approved splash/start-screen designs. Each variant also fixes the dome
/// geometry (see [DomeStyle]): A = egg-top (H/W 0.59), B = semicircle
/// (H/W 0.50), C = pointed/onion (H/W 0.68).
enum SplashVariant {
  night('A — ليل النجوم', 'قبة بيضاوية من الأعلى H/W = 0.59'),
  light('B — النهار النقي', 'قبة نصف دائرة H/W = 0.50'),
  goldLine('C — خط ذهبي', 'قبة بصلية مدبّبة H/W = 0.68');

  SplashVariant(this.label, this.domeLabel);

  final String label;
  final String domeLabel;
}

/// Brightness preference that drives the automatic splash choice.
enum SplashBrightnessMode { light, dark, system }

/// Day window for the automatic (system) choice: light splash from
/// [splashDayStartHour] (inclusive) to [splashDayEndHour] (exclusive).
const int splashDayStartHour = 6;
const int splashDayEndHour = 18;

/// Automatic variant: explicit light -> B, explicit dark -> A,
/// system -> by the clock at the moment the app is opened.
SplashVariant resolveSplashVariant(SplashBrightnessMode mode, DateTime now) {
  return switch (mode) {
    SplashBrightnessMode.light => SplashVariant.light,
    SplashBrightnessMode.dark => SplashVariant.night,
    SplashBrightnessMode.system =>
      now.hour >= splashDayStartHour && now.hour < splashDayEndHour
          ? SplashVariant.light
          : SplashVariant.night,
  };
}

/// Splash that picks A/B automatically from [brightnessMode] and the clock.
class AutoSplashScreen extends StatelessWidget {
  const AutoSplashScreen({
    super.key,
    required this.brightnessMode,
    this.now,
    this.appTitle,
    this.tagline,
  });

  final SplashBrightnessMode brightnessMode;

  /// Injectable clock for tests; defaults to the opening time.
  final DateTime? now;

  /// Localized strings; falls back to the Arabic defaults in [SplashScreen].
  final String? appTitle;
  final String? tagline;

  @override
  Widget build(BuildContext context) {
    return SplashScreen(
      variant: resolveSplashVariant(brightnessMode, now ?? DateTime.now()),
      appTitle: appTitle ?? 'المسلم برو',
      tagline: tagline ?? 'أذكارك، قرآنك، صلاتك',
    );
  }
}

/// Start (splash) screen. Purely presentational: the caller decides how
/// long it stays (native splash -> this -> first real screen).
class SplashScreen extends StatelessWidget {
  const SplashScreen({
    super.key,
    required this.variant,
    this.appTitle = 'المسلم برو',
    this.tagline = 'أذكارك، قرآنك، صلاتك',
  });

  final SplashVariant variant;
  final String appTitle;
  final String tagline;

  @override
  Widget build(BuildContext context) {
    return switch (variant) {
      SplashVariant.night => _NightSplash(title: appTitle, tagline: tagline),
      SplashVariant.light => _LightSplash(title: appTitle, tagline: tagline),
      SplashVariant.goldLine => _GoldLineSplash(title: appTitle),
    };
  }
}

class _Divider extends StatelessWidget {
  const _Divider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _line(),
        const SizedBox(width: 10),
        Transform.rotate(
          angle: math.pi / 4,
          child: Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(border: Border.all(color: color)),
          ),
        ),
        const SizedBox(width: 10),
        _line(),
      ],
    );
  }

  Widget _line() => Container(width: 52, height: 1.4, color: color);
}

/// The three "..." dots under the tagline, bouncing one after another so the
/// splash feels alive while data loads behind it.
class _Dots extends StatelessWidget {
  const _Dots({super.key, required this.colors, required this.animation});

  final List<Color> colors;

  /// Looping idle phase driving the bounce.
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    // Decorative: keep screen readers out of the busywork.
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
          // Isolate the bouncing dots so their frames never repaint the
          // mosque and title layers underneath.
          return RepaintBoundary(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (i, color) in colors.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  _dot(i, color, reduceMotion),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _dot(int i, Color color, bool reduceMotion) {
    // Four waves per idle loop (~1.3s each); each dot peaks a third of a wave
    // after the previous one, like a typing indicator.
    final wave = (animation.value * 4 + i / colors.length) % 1;
    final lift = reduceMotion ? 0.0 : math.sin(wave * math.pi);
    return Opacity(
      opacity: 0.55 + 0.45 * lift,
      child: Transform.translate(
        offset: Offset(0, -5 * lift),
        child: Transform.scale(
          scale: 1 + 0.3 * lift,
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

/// Slim indeterminate loading bar: a glowing segment sweeps along the track
/// (right-to-left in RTL) until the splash hands over to the first screen.
class _LoadingBar extends StatelessWidget {
  const _LoadingBar({
    super.key,
    required this.animation,
    required this.color,
    required this.trackColor,
    this.width = 150,
    this.height = 4,
  });

  /// Looping idle phase driving the sweep.
  final Animation<double> animation;
  final Color color;
  final Color trackColor;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    // Decorative: keep screen readers out of the busywork.
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final rtl = Directionality.of(context) == TextDirection.rtl;
            // Two sweeps per idle loop (~2.6s each); frozen mid-track when
            // the user asked the system to reduce motion.
            final t = reduceMotion ? 0.65 : (animation.value * 2) % 1;
            final segmentWidth = width * 0.42;
            final travel = -segmentWidth + t * (width + segmentWidth);
            // Isolate the sweeping segment so its frames never repaint the
            // mosque and title layers underneath.
            return RepaintBoundary(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: trackColor,
                        borderRadius: BorderRadius.circular(height / 2),
                      ),
                    ),
                  ),
                  Positioned(
                    left: rtl ? null : travel,
                    right: rtl ? travel : null,
                    top: 0,
                    bottom: 0,
                    width: segmentWidth,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(height / 2),
                        gradient: LinearGradient(
                          colors: [color.withAlpha(0), color, color.withAlpha(0)],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Crescent moon that can be placed on any background (gradient included).
class _CrescentPainter extends CustomPainter {
  const _CrescentPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    canvas.drawPath(crescentPath(r, r, r), Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CrescentPainter oldDelegate) => oldDelegate.color != color;
}

/// Scattered stars for the night sky (deterministic seed).
class _StarsPainter extends CustomPainter {
  const _StarsPainter({this.twinkle = 0});

  /// 0..1 phase of the idle twinkle animation.
  final double twinkle;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(7);
    final paint = Paint();
    for (var i = 0; i < 160; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height * 0.62;
      final r = random.nextDouble() * 1.4 + 0.7;
      final base = random.nextInt(160) + 60;
      // Gentle, out-of-phase shimmer so the sky feels alive.
      final pulse = 0.72 + 0.28 * math.sin(twinkle * 2 * math.pi + i * 0.9);
      final alpha = (base * pulse).round().clamp(0, 255);
      paint.color = const Color(0xFFFFF4CD).withAlpha(alpha);
      // Slow parallax drift on top of the shimmer, so the sky itself moves.
      final drift = Offset(
        math.cos(twinkle * 2 * math.pi + i * 0.35) * 1.4,
        math.sin(twinkle * 2 * math.pi + i * 0.35) * 1.2,
      );
      canvas.drawCircle(Offset(x, y) + drift, r, paint);
    }

    // A handful of larger four-point sparkles that grow, shrink and slowly
    // turn — the visible star animation of the night sky.
    final sparkleRandom = math.Random(21);
    final sparklePaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 16; i++) {
      final centre = Offset(
        sparkleRandom.nextDouble() * size.width,
        sparkleRandom.nextDouble() * size.height * 0.55,
      );
      final baseRadius = 4 + sparkleRandom.nextDouble() * 5;
      // Sparkles twinkle twice per idle loop, out of phase with each other.
      final tw = 0.5 + 0.5 * math.sin(twinkle * 4 * math.pi + i * 1.7);
      final radius = baseRadius * (0.35 + 0.85 * tw);
      final rotation = i * 0.6 + (tw - 0.5) * 0.5;
      sparklePaint.color = const Color(0xFFFFF4CD).withAlpha((90 + 165 * tw).round());
      final path = Path();
      for (var j = 0; j < 8; j++) {
        final angle = rotation + j * math.pi / 4;
        final rad = j.isEven ? radius : radius * 0.18;
        final point = Offset(
          centre.dx + rad * math.cos(angle),
          centre.dy + rad * math.sin(angle),
        );
        j == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path..close(), sparklePaint);
    }

    _shootingStar(canvas, size);
  }

  /// A short meteor streak that crosses the upper sky once per idle loop,
  /// fading in and out so it never feels like a looping glitch.
  void _shootingStar(Canvas canvas, Size size) {
    const start = 0.38;
    const duration = 0.16;
    if (twinkle < start || twinkle > start + duration) return;
    final p = (twinkle - start) / duration;
    // Smoothstep easing: the meteor accelerates off-screen and settles away.
    final eased = p * p * (3 - 2 * p);
    final from = Offset(size.width * 0.80, size.height * 0.06);
    final to = Offset(size.width * 0.26, size.height * 0.38);
    final head = Offset.lerp(from, to, eased)!;
    final direction = head - from;
    final length = direction.distance;
    if (length == 0) return;
    final unit = direction / length;
    final tail = head - unit * math.min(120.0, length);
    final fade = math.sin(p * math.pi).clamp(0.0, 1.0);
    const headColor = Color(0xFFFFF4CD);
    final trailPaint = Paint()
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..shader = ui.Gradient.linear(tail, head, [
        headColor.withAlpha(0),
        headColor.withAlpha((220 * fade).round()),
      ]);
    canvas.drawLine(tail, head, trailPaint);
    canvas.drawCircle(head, 2.6, Paint()..color = headColor.withAlpha((200 * fade).round()));
  }

  @override
  bool shouldRepaint(covariant _StarsPainter oldDelegate) => oldDelegate.twinkle != twinkle;
}

/// Faint 8-point-star pattern used on the light/gold backgrounds.
class _StarPatternPainter extends CustomPainter {
  const _StarPatternPainter({
    required this.color,
    required this.radius,
    this.cornerStars = false,
    this.twinkle = 0,
  });

  final Color color;
  final double radius;

  /// Gold-line variant: only a few stars in the corners.
  /// Light variant: a top band kept clear of the centred title block.
  final bool cornerStars;

  /// 0..1 phase of the idle shimmer.
  final double twinkle;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    var index = 0;
    void star(Offset centre, double r, double rotation) {
      // Out-of-phase shimmer so the pattern breathes instead of sitting dead
      // still: alpha, size and a slight turn all pulse together.
      final tw = 0.5 + 0.5 * math.sin(twinkle * 2 * math.pi + index * 0.7);
      paint.color = color.withAlpha((70 + 185 * tw).round().clamp(0, 255));
      index++;
      final scaledRadius = r * (0.82 + 0.36 * tw);
      final turned = rotation + (tw - 0.5) * 0.35;
      final path = Path();
      for (var i = 0; i < 16; i++) {
        final angle = turned + i * math.pi / 8;
        final rad = i.isEven ? scaledRadius : scaledRadius * 0.48;
        final point = Offset(
          centre.dx + rad * math.cos(angle),
          centre.dy + rad * math.sin(angle),
        );
        i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path..close(), paint);
    }

    if (cornerStars) {
      // Gold-line variant: a few stars in the corners.
      for (final (fx, fy, fr) in const [
        (0.10, 0.07, 1.0),
        (0.90, 0.09, 0.85),
        (0.16, 0.155, 0.6),
        (0.84, 0.17, 0.6),
      ]) {
        star(Offset(size.width * fx, size.height * fy), radius * fr, 22.5 * math.pi / 180);
      }
    } else {
      // Light variant: top band, kept clear of the centred title block.
      for (var gy = 1; gy <= 4; gy++) {
        for (var gx = 0; gx <= 6; gx++) {
          final centre = Offset(
            gx * size.width / 6 + (gy.isOdd ? 30 : 0),
            gy * size.height / 16,
          );
          if ((centre.dx - size.width / 2).abs() < 100 && centre.dy > size.height * 0.09) {
            continue;
          }
          star(centre, radius, 0);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StarPatternPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.cornerStars != cornerStars ||
        oldDelegate.twinkle != twinkle;
  }
}

/// Flat rooftops + tiny domes behind the main mosque (night variant).
class _SkylinePainter extends CustomPainter {
  const _SkylinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF14454F).withAlpha(170);
    final base = size.height;
    for (final (x0, x1, top) in const [
      (0.0, 0.20, 0.885),
      (0.20, 0.34, 0.915),
      (0.34, 0.52, 0.87),
      (0.52, 0.68, 0.905),
      (0.68, 0.84, 0.875),
      (0.84, 1.0, 0.90),
    ]) {
      canvas.drawRect(
        Rect.fromLTRB(x0 * size.width, top * size.height, x1 * size.width, base),
        paint,
      );
    }
    for (final (cx, w) in const [(0.27, 0.07), (0.60, 0.08), (0.91, 0.06)]) {
      final r = w * size.width / 2;
      final topY =
          (cx == 0.27
              ? 0.915
              : cx == 0.60
              ? 0.905
              : 0.90) *
          size.height;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx * size.width, topY), radius: r),
        math.pi,
        math.pi,
        true,
        paint,
      );
    }
    // One slim minaret silhouette.
    canvas.drawRect(
      Rect.fromLTRB(0.665 * size.width, 0.80 * size.height, 0.682 * size.width, base),
      paint,
    );
    final cap = Path()
      ..moveTo(0.660 * size.width, 0.81 * size.height)
      ..lineTo(0.687 * size.width, 0.81 * size.height)
      ..lineTo(0.6735 * size.width, 0.765 * size.height)
      ..close();
    canvas.drawPath(cap, paint);
  }

  @override
  bool shouldRepaint(covariant _SkylinePainter oldDelegate) => false;
}

/// The launcher emblem (`assets/images/app_icon.png`: transparent artwork,
/// centred on its alpha bbox — sized up to match the old opaque tile).
class _IconTile extends StatelessWidget {
  const _IconTile();

  static const double size = 84;

  @override
  Widget build(BuildContext context) {
    return Image.asset('assets/images/app_icon.png', width: size, height: size);
  }
}

Widget _mosque(
  double width, {
  required DomeStyle domeStyle,
  Color? fillColor,
  List<Color>? fillGradient,
  Color? finialColor,
  Color? windowColor,
  Color? doorColor,
  Color? strokeColor,
  double strokeWidth = 3.4,
  bool glowWindows = false,
}) {
  return SizedBox(
    width: width,
    height: width * MosqueSilhouettePainter.viewBoxHeight / MosqueSilhouettePainter.viewBoxWidth,
    child: CustomPaint(
      painter: MosqueSilhouettePainter(
        domeStyle: domeStyle,
        fillColor: fillColor,
        fillGradient: fillGradient,
        finialColor: finialColor,
        windowColor: windowColor,
        doorColor: doorColor,
        strokeColor: strokeColor,
        strokeWidth: strokeWidth,
        glowWindows: glowWindows,
      ),
    ),
  );
}

// ---------------- motion ----------------

/// Drives the splash: a one-shot [entrance] (0→1 over ~1.1s) and a looping
/// [idle] phase used for the twinkling stars, floating crescent and the very
/// subtle emblem breathing.
class _Motion extends StatefulWidget {
  const _Motion({required this.builder});

  final Widget Function(BuildContext context, Animation<double> entrance, Animation<double> idle)
  builder;

  @override
  State<_Motion> createState() => _MotionState();
}

class _MotionState extends State<_Motion> with TickerProviderStateMixin {
  static const Duration _entranceDuration = Duration(milliseconds: 1100);

  /// Largest time slice the entrance may advance per painted frame. A stalled
  /// renderer (cold start, shader warm-up) hands us a multi-second delta; capping
  /// it means the animation is *seen* frame by frame instead of jumping to its
  /// end before anything reaches the screen.
  static const Duration _maxStep = Duration(milliseconds: 32);

  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: _entranceDuration,
  );
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  );

  late final _ticker = createTicker(_onTick);
  Duration? _lastTick;

  /// Set once the entrance has been (re)played on a rasterized frame, so a
  /// later hiccup never restarts the reveal mid-way.
  bool _replayedOnScreen = false;

  /// Mirrors the system "disable animations" setting: the splash then shows
  /// its final frame statically instead of animating entrance, stars, dots
  /// and loading bar.
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _idle.repeat();
    _playEntrance();
    WidgetsBinding.instance.addTimingsCallback(_onFrameTimings);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion == _reduceMotion) return;
    _reduceMotion = reduceMotion;
    if (reduceMotion) {
      _idle.stop();
      _idle.value = 0.25;
      _entrance.value = 1;
      _ticker.stop();
      _lastTick = null;
    } else if (!_idle.isAnimating) {
      _idle.repeat();
    }
  }

  void _playEntrance() {
    if (_reduceMotion) {
      _entrance.value = 1;
      return;
    }
    _entrance.value = 0;
    _lastTick = null;
    if (_ticker.isActive) _ticker.stop();
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    final last = _lastTick;
    _lastTick = elapsed;
    if (last == null) return;

    var step = elapsed - last;
    if (step > _maxStep) step = _maxStep;
    final next = _entrance.value + step.inMicroseconds / _entranceDuration.inMicroseconds;
    if (next >= 1) {
      _entrance.value = 1;
      _ticker.stop();
      _lastTick = null;
    } else {
      _entrance.value = next;
    }
  }

  void _onFrameTimings(List<ui.FrameTiming> timings) {
    final painted = timings.any(
      (timing) => timing.timestampInMicroseconds(ui.FramePhase.rasterFinish) > 0,
    );
    if (!painted || _replayedOnScreen || !mounted || _reduceMotion) return;

    // Flutter draws behind the native starting window, so the entrance can be
    // half over before anything is visible. Restart it on the first frame that
    // is actually rasterized — harmless if it just started.
    _replayedOnScreen = true;
    _playEntrance();
  }

  @override
  void dispose() {
    try {
      WidgetsBinding.instance.removeTimingsCallback(_onFrameTimings);
    } catch (_) {
      // Some test bindings reset the callback registry before disposal.
    }
    _ticker.dispose();
    _entrance.dispose();
    _idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _entrance, _idle);
}

/// Fades its child in while it rises (and optionally scales up) inside the
/// [begin]..[end] slice of the splash entrance.
class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.animation,
    required this.begin,
    required this.end,
    required this.child,
    this.rise = 18,
    this.scaleFrom = 1,
  });

  final Animation<double> animation;
  final double begin;
  final double end;
  final Widget child;
  final double rise;
  final double scaleFrom;

  @override
  Widget build(BuildContext context) {
    final interval = Interval(begin, end);
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(interval.transform(animation.value));
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * rise),
            child: scaleFrom == 1
                ? child
                : Transform.scale(scale: scaleFrom + (1 - scaleFrom) * t, child: child),
          ),
        );
      },
    );
  }
}

/// Gentle looping motion: a float (vertical bob) plus an optional breathe
/// (scale pulse). Used for the emblem and the crescent.
class _Float extends StatelessWidget {
  const _Float({
    required this.idle,
    required this.child,
    this.amplitude = 3,
    this.pulse = 0.016,
  });

  final Animation<double> idle;
  final Widget child;
  final double amplitude;
  final double pulse;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: idle,
      child: child,
      builder: (context, child) {
        final phase = idle.value * 2 * math.pi;
        return Transform.translate(
          offset: Offset(0, math.sin(phase) * amplitude),
          child: pulse == 0
              ? child
              : Transform.scale(scale: 1 + pulse * math.sin(phase), child: child),
        );
      },
    );
  }
}

// ---------------- A: night skyline ----------------

class _NightSplash extends StatelessWidget {
  const _NightSplash({required this.title, required this.tagline});

  final String title;
  final String tagline;

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFE8C888);
    return Scaffold(
      body: _Motion(
        builder: (context, entrance, idle) => LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            return Stack(
              children: [
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF081E26),
                          Color(0xFF10424C),
                          Color(0xFF0D3038),
                          Color(0xFF071C21),
                        ],
                        stops: [0, 0.45, 0.75, 1],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: idle,
                    builder: (context, _) => RepaintBoundary(
                      child: CustomPaint(painter: _StarsPainter(twinkle: idle.value)),
                    ),
                  ),
                ),
                Positioned(
                  right: size.width * 0.08,
                  top: size.height * 0.075,
                  child: _Reveal(
                    animation: entrance,
                    begin: 0.05,
                    end: 0.5,
                    rise: -12,
                    child: _Float(
                      idle: idle,
                      amplitude: 5,
                      pulse: 0,
                      child: const SizedBox(
                        width: 58,
                        height: 58,
                        child: CustomPaint(painter: _CrescentPainter(Color(0xFFF6E2AA))),
                      ),
                    ),
                  ),
                ),
                // Back skyline, then the mosque itself (egg-top dome).
                Positioned(
                  bottom: 0,
                  left: 0,
                  width: size.width,
                  height: size.height * 0.16,
                  child: _Reveal(
                    animation: entrance,
                    begin: 0.05,
                    end: 0.7,
                    rise: 22,
                    child: const CustomPaint(painter: _SkylinePainter()),
                  ),
                ),
                Positioned(
                  bottom: -4,
                  left: (size.width - size.width * 1.16) / 2,
                  child: _Reveal(
                    animation: entrance,
                    begin: 0.12,
                    end: 1,
                    rise: 48,
                    child: _mosque(
                      size.width * 1.16,
                      domeStyle: DomeStyle.eggTop,
                      fillColor: const Color(0xFF051A1F),
                      finialColor: gold,
                      windowColor: const Color(0xFFFFE0A0),
                      doorColor: const Color(0xFFF0BE6E),
                      glowWindows: true,
                    ),
                  ),
                ),
                Positioned(
                  top: size.height * 0.135,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      _Reveal(
                        animation: entrance,
                        begin: 0,
                        end: 0.42,
                        rise: 10,
                        scaleFrom: 0.86,
                        child: _Float(
                          idle: idle,
                          child: Image.asset('assets/images/app_icon.png', width: 84, height: 84),
                        ),
                      ),
                      SizedBox(height: size.height * 0.038),
                      _Reveal(
                        animation: entrance,
                        begin: 0.1,
                        end: 0.62,
                        rise: 14,
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 29,
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFF8F0D6),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _Reveal(
                        animation: entrance,
                        begin: 0.2,
                        end: 0.75,
                        rise: 8,
                        scaleFrom: 0.5,
                        child: const _Divider(color: gold),
                      ),
                      const SizedBox(height: 14),
                      _Reveal(
                        animation: entrance,
                        begin: 0.26,
                        end: 0.8,
                        rise: 10,
                        child: Text(
                          tagline,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontFamily: 'Cairo',
                            color: Color(0xFFBFE3EA),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _Reveal(
                        animation: entrance,
                        begin: 0.32,
                        end: 0.88,
                        rise: 8,
                        child: _LoadingBar(
                          key: const ValueKey('splashLoadingBar'),
                          animation: idle,
                          color: gold,
                          trackColor: gold.withAlpha(45),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _Reveal(
                        animation: entrance,
                        begin: 0.38,
                        end: 0.94,
                        rise: 8,
                        child: _Dots(
                          key: const ValueKey('splashDots'),
                          colors: const [gold, gold, gold],
                          animation: idle,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ---------------- B: light minimal ----------------

class _LightSplash extends StatelessWidget {
  const _LightSplash({required this.title, required this.tagline});

  final String title;
  final String tagline;

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFCB9F4F);
    const teal = Color(0xFF176A7C);
    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EC),
      body: _Motion(
        builder: (context, entrance, idle) => LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            return Stack(
              children: [
                Positioned.fill(
                  child: _Reveal(
                    animation: entrance,
                    begin: 0,
                    end: 0.6,
                    rise: 0,
                    child: AnimatedBuilder(
                      animation: idle,
                      builder: (context, _) => RepaintBoundary(
                        child: CustomPaint(
                          painter: _StarPatternPainter(
                            color: const Color(0xFF1F7A8C),
                            radius: 12.5,
                            twinkle: idle.value,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -4,
                  left: (size.width - size.width * 1.10) / 2,
                  child: _Reveal(
                    animation: entrance,
                    begin: 0.12,
                    end: 1,
                    rise: 48,
                    child: _mosque(
                      size.width * 1.10,
                      domeStyle: DomeStyle.semicircle,
                      fillGradient: const [Color(0xFF3AA9BA), Color(0xFF176A7C)],
                      finialColor: gold,
                      windowColor: const Color(0xFFFFF6E0),
                      doorColor: const Color(0xFFFFF6E0),
                    ),
                  ),
                ),
                Positioned(
                  top: size.height * 0.155,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      _Reveal(
                        animation: entrance,
                        begin: 0,
                        end: 0.42,
                        rise: 10,
                        scaleFrom: 0.86,
                        child: _Float(
                          idle: idle,
                          child: const _IconTile(),
                        ),
                      ),
                      SizedBox(height: size.height * 0.038),
                      _Reveal(
                        animation: entrance,
                        begin: 0.1,
                        end: 0.62,
                        rise: 14,
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 29,
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF10363E),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _Reveal(
                        animation: entrance,
                        begin: 0.2,
                        end: 0.75,
                        rise: 8,
                        scaleFrom: 0.5,
                        child: const _Divider(color: gold),
                      ),
                      const SizedBox(height: 14),
                      _Reveal(
                        animation: entrance,
                        begin: 0.26,
                        end: 0.8,
                        rise: 10,
                        child: Text(
                          tagline,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontFamily: 'Cairo',
                            // #4A6A71 on the cream background = 5.3:1 (WCAG AA).
                            color: Color(0xFF4A6A71),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _Reveal(
                        animation: entrance,
                        begin: 0.32,
                        end: 0.88,
                        rise: 8,
                        child: _LoadingBar(
                          key: const ValueKey('splashLoadingBar'),
                          animation: idle,
                          color: gold,
                          trackColor: teal.withAlpha(40),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _Reveal(
                        animation: entrance,
                        begin: 0.38,
                        end: 0.94,
                        rise: 8,
                        child: _Dots(
                          key: const ValueKey('splashDots'),
                          colors: const [teal, gold, teal],
                          animation: idle,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ---------------- C: gold line art ----------------

class _GoldLineSplash extends StatelessWidget {
  const _GoldLineSplash({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFE8C888);
    return Scaffold(
      body: _Motion(
        builder: (context, entrance, idle) => LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            return Stack(
              children: [
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF262626), Color(0xFF1E1E1E), Color(0xFF161616)],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: idle,
                    builder: (context, _) => RepaintBoundary(
                      child: CustomPaint(
                        painter: _StarPatternPainter(
                          color: const Color(0xFFE8C888),
                          radius: 15,
                          cornerStars: true,
                          twinkle: idle.value,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -6,
                  left: (size.width - size.width * 1.06) / 2,
                  child: _Reveal(
                    animation: entrance,
                    begin: 0.12,
                    end: 1,
                    rise: 48,
                    child: _mosque(
                      size.width * 1.06,
                      domeStyle: DomeStyle.pointed,
                      fillColor: gold.withAlpha(14),
                      finialColor: gold,
                      strokeColor: gold,
                      strokeWidth: 5,
                    ),
                  ),
                ),
                Positioned(
                  top: size.height * 0.185,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      _Reveal(
                        animation: entrance,
                        begin: 0,
                        end: 0.42,
                        rise: 10,
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 31,
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFF0DEB2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _Reveal(
                        animation: entrance,
                        begin: 0.1,
                        end: 0.55,
                        rise: 8,
                        child: const Text(
                          'A L M O S L E M   P R O',
                          style: TextStyle(
                            fontSize: 8.5,
                            letterSpacing: 3,
                            color: Color(0xFFAA9668),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _Reveal(
                        animation: entrance,
                        begin: 0.2,
                        end: 0.68,
                        rise: 8,
                        scaleFrom: 0.5,
                        child: const _Divider(color: gold),
                      ),
                      const SizedBox(height: 18),
                      // Slim loading bar sweeping while the splash is visible.
                      _Reveal(
                        animation: entrance,
                        begin: 0.3,
                        end: 0.85,
                        rise: 8,
                        child: _LoadingBar(
                          key: const ValueKey('splashLoadingBar'),
                          animation: idle,
                          color: gold,
                          trackColor: gold.withAlpha(60),
                          width: 120,
                          height: 3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
