import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/lane_palette.dart';

class StreetPainter extends CustomPainter {
  StreetPainter({required this.t, required this.reduceMotion, this.dim = 0});

  final double t;
  final bool reduceMotion;
  final double dim;

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0A1424), Color(0xFF1A2740), Color(0xFF2A241C)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);

    _shop(canvas, Rect.fromLTWH(0, size.height * 0.08, size.width * 0.42, size.height * 0.42));
    _shop(
      canvas,
      Rect.fromLTWH(size.width * 0.58, size.height * 0.06, size.width * 0.42, size.height * 0.46),
    );

    final pavementTop = size.height * 0.58;
    final pavement = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Color(0xFF243044), Color(0xFF151B24)],
      ).createShader(Rect.fromLTWH(0, pavementTop, size.width, size.height - pavementTop));
    canvas.drawRect(Rect.fromLTWH(0, pavementTop, size.width, size.height - pavementTop), pavement);

    final cobble = Paint()..color = const Color(0x332A3344);
    for (var y = pavementTop; y < size.height; y += 18) {
      for (var x = ((y / 18).floor().isEven ? 0.0 : 14.0); x < size.width; x += 28) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, y, 24, 14), const Radius.circular(3)),
          cobble,
        );
      }
    }

    final wet = Paint()
      ..shader = LinearGradient(
        colors: [
          LanePalette.window.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, pavementTop, size.width, 80));
    canvas.drawRect(Rect.fromLTWH(0, pavementTop, size.width, 90), wet);

    _rain(canvas, size);

    if (dim > 0) {
      canvas.drawRect(Offset.zero & size, Paint()..color = Color.fromRGBO(6, 8, 12, dim));
    }
  }

  void _shop(Canvas canvas, Rect rect) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      Paint()..color = const Color(0xFF1A1614),
    );
    final window = Rect.fromLTWH(rect.left + 16, rect.top + 28, rect.width - 32, rect.height * 0.42);
    canvas.drawRRect(
      RRect.fromRectAndRadius(window, const Radius.circular(4)),
      Paint()..color = const Color(0xCCE0A24A),
    );
    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.bottom - 18, rect.width, 10),
      Paint()..color = const Color(0xFF6A3A28),
    );
  }

  void _rain(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x66D6E4F5)
      ..strokeWidth = 1.1;
    final drift = reduceMotion ? 0.0 : t;
    final count = reduceMotion ? 28 : 70;
    for (var i = 0; i < count; i++) {
      final x = (i * 47 + drift * 80) % size.width;
      final y = (i * 89 + drift * size.height * 1.4) % size.height;
      canvas.drawLine(Offset(x, y), Offset(x - 3, y + 12), paint);
    }
  }

  @override
  bool shouldRepaint(covariant StreetPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.reduceMotion != reduceMotion || oldDelegate.dim != dim;
}

class RainLayer extends StatefulWidget {
  const RainLayer({super.key, required this.reduceMotion, this.dim = 0, this.child});

  final bool reduceMotion;
  final double dim;
  final Widget? child;

  @override
  State<RainLayer> createState() => _RainLayerState();
}

class _RainLayerState extends State<RainLayer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 8))
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: StreetPainter(
            t: widget.reduceMotion ? 0 : _controller.value,
            reduceMotion: widget.reduceMotion,
            dim: widget.dim,
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

double pulse(double t) => 0.5 + 0.5 * sin(t * pi * 2);
