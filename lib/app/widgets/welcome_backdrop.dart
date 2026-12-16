import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A viewport-sized canvas keeps ambient movement separate from page layout.
class WelcomeBackdrop extends StatefulWidget {
  const WelcomeBackdrop({required this.child, super.key});

  final Widget child;

  @override
  State<WelcomeBackdrop> createState() => _WelcomeBackdropState();
}

class _WelcomeBackdropState extends State<WelcomeBackdrop>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );
  bool _paused = false;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    _syncMotion();
  }

  void _syncMotion() {
    if (_reduced || _paused || !TickerMode.valuesOf(context).enabled) {
      _motion.stop();
    } else if (!_motion.isAnimating) {
      _motion.repeat();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Positioned.fill(
        child: IgnorePointer(
          child: ExcludeSemantics(
            child: RepaintBoundary(
              child: CustomPaint(painter: _AmbientPainter(_motion)),
            ),
          ),
        ),
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_reduced)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 8, right: 16),
                child: TextButton.icon(
                  onPressed: () {
                    setState(() => _paused = !_paused);
                    _syncMotion();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF373084),
                    backgroundColor: const Color(0xDDEDE9FE),
                  ),
                  icon: Icon(
                    _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                    size: 18,
                  ),
                  label: Text(_paused ? 'Animar fondo' : 'Pausar fondo'),
                ),
              ),
            ),
          Expanded(child: widget.child),
        ],
      ),
    ],
  );
}

class _AmbientPainter extends CustomPainter {
  _AmbientPainter(this.motion) : super(repaint: motion);

  final Animation<double> motion;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final phase = motion.value * math.pi * 2;
    final unit = math.min(size.width, size.height);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFDBD2F5), Color(0xFFE4DFF8), Color(0xFFCBE8DE)],
          stops: [0, .55, 1],
        ).createShader(bounds),
    );

    void glow(Offset center, double radius, Color color) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    glow(
      Offset(
        size.width * (.12 + .14 * math.sin(phase)),
        size.height * (.25 + .14 * math.cos(phase)),
      ),
      unit * .85,
      const Color(0x667C63D9),
    );
    glow(
      Offset(
        size.width * (.88 + .12 * math.cos(phase)),
        size.height * (.65 + .18 * math.sin(phase)),
      ),
      unit * .8,
      const Color(0x6653BDA0),
    );

    // Long, translucent ribbons give the open margins a gentle rhythm.
    for (var i = 0; i < 3; i++) {
      final y = size.height * (.18 + i * .32);
      final sway = math.sin(phase + i * 1.7) * unit * .12;
      final path = Path()
        ..moveTo(-40, y + sway)
        ..cubicTo(
          size.width * .3,
          y - unit * .3 + sway,
          size.width * .65,
          y + unit * .3 - sway,
          size.width + 40,
          y - sway,
        );
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0x227265B2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    for (var i = 0; i < 14; i++) {
      final angle = phase + i * 2.4;
      final center = Offset(
        size.width * ((i * .137 + .06) % 1) + math.sin(angle) * 18,
        size.height * ((i * .213 + .08) % 1) + math.cos(angle) * 22,
      );
      canvas.drawCircle(
        center,
        i.isEven ? 3 : 5,
        Paint()
          ..color = i.isEven
              ? const Color(0x336451AF)
              : const Color(0x33509C88),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientPainter oldDelegate) =>
      oldDelegate.motion != motion;
}
