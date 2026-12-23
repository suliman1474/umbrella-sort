import 'dart:math';

import 'package:material_ui/material_ui.dart';

class StreetPainter extends CustomPainter {
  StreetPainter({required this.t, required this.reduceMotion, this.dim = 0});

  final double t;
  final bool reduceMotion;
  final double dim;

  @override
  void paint(Canvas canvas, Size size) {
    _sky(canvas, size);
    _farStreet(canvas, size);
    _shopFront(
      canvas,
      Rect.fromLTWH(-8, size.height * 0.07, size.width * 0.48, size.height * 0.52),
      sign: 'PARASOLS',
      awning: const Color(0xFF6B2A28),
    );
    _shopFront(
      canvas,
      Rect.fromLTWH(size.width * 0.54, size.height * 0.05, size.width * 0.50, size.height * 0.54),
      sign: 'TAILOR',
      awning: const Color(0xFF2A3F55),
    );
    _lamp(canvas, Offset(size.width * 0.50, size.height * 0.10), size.height * 0.50);
    _pavement(canvas, size);
    _reflections(canvas, size);
    _leaningUmbrella(canvas, size);
    _rain(canvas, size);
    _vignette(canvas, size);

    if (dim > 0) {
      canvas.drawRect(Offset.zero & size, Paint()..color = Color.fromRGBO(4, 6, 10, dim));
    }
  }

  void _sky(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF070B14), Color(0xFF121A2C), Color(0xFF1C2433)],
        ).createShader(Offset.zero & size),
    );
    final cloud = Paint()..color = const Color(0x331C2838);
    canvas.drawOval(Rect.fromLTWH(-20, 8, size.width * 0.7, 70), cloud);
    canvas.drawOval(Rect.fromLTWH(size.width * 0.35, -10, size.width * 0.8, 80), cloud);
  }

  void _farStreet(Canvas canvas, Size size) {
    final vanish = Offset(size.width * 0.5, size.height * 0.46);
    final road = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width, size.height)
      ..lineTo(vanish.dx + 28, vanish.dy)
      ..lineTo(vanish.dx - 28, vanish.dy)
      ..close();
    canvas.drawPath(road, Paint()..color = const Color(0xFF151A22));
  }

  void _shopFront(Canvas canvas, Rect rect, {required String sign, required Color awning}) {
    final brick = Paint()..color = const Color(0xFF3A2A24);
    canvas.drawRect(rect, brick);
    final mortar = Paint()
      ..color = const Color(0xFF2A1E1A)
      ..strokeWidth = 1;
    for (var y = rect.top; y < rect.bottom; y += 9) {
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), mortar);
    }
    for (var y = rect.top; y < rect.bottom; y += 18) {
      for (var x = rect.left + ((y / 9).floor().isEven ? 0 : 10); x < rect.right; x += 20) {
        canvas.drawLine(Offset(x, y), Offset(x, y + 9), mortar);
      }
    }

    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.top, rect.width, 16),
      Paint()..color = const Color(0xFF2A221C),
    );

    final window = Rect.fromLTWH(
      rect.left + rect.width * 0.12,
      rect.top + rect.height * 0.18,
      rect.width * 0.76,
      rect.height * 0.42,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(window.inflate(5), const Radius.circular(3)),
      Paint()..color = const Color(0xFF1A140F),
    );
    canvas.drawRect(
      window,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF0C56A), Color(0xFFC47A2A), Color(0xFF8A4A18)],
        ).createShader(window),
    );
    final mullion = Paint()
      ..color = const Color(0xFF2A1C12)
      ..strokeWidth = 3;
    canvas.drawLine(Offset(window.center.dx, window.top), Offset(window.center.dx, window.bottom), mullion);
    canvas.drawLine(Offset(window.left, window.center.dy), Offset(window.right, window.center.dy), mullion);
    canvas.drawRect(
      window,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = const Color(0xFF3A2818),
    );
    canvas.drawRect(
      Rect.fromLTWH(window.left + 6, window.top + 6, window.width * 0.28, window.height * 0.22),
      Paint()..color = const Color(0x55FFF1C2),
    );

    final awningRect = Rect.fromLTWH(rect.left + 6, window.bottom + 8, rect.width - 12, 22);
    final stripeW = awningRect.width / 8;
    for (var i = 0; i < 8; i++) {
      canvas.drawRect(
        Rect.fromLTWH(awningRect.left + i * stripeW, awningRect.top, stripeW, awningRect.height),
        Paint()..color = i.isEven ? awning : const Color(0xFFE8D7B0),
      );
    }
    final scallop = Path()..moveTo(awningRect.left, awningRect.bottom);
    for (var i = 0; i < 8; i++) {
      final x = awningRect.left + i * stripeW;
      scallop.quadraticBezierTo(x + stripeW / 2, awningRect.bottom + 8, x + stripeW, awningRect.bottom);
    }
    canvas.drawPath(scallop, Paint()..color = awning.withValues(alpha: 0.9));

    final door = Rect.fromLTWH(
      rect.left + rect.width * 0.38,
      rect.bottom - rect.height * 0.28,
      rect.width * 0.24,
      rect.height * 0.28,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(door, const Radius.circular(2)),
      Paint()..color = const Color(0xFF241810),
    );
    canvas.drawCircle(Offset(door.right - 8, door.center.dy), 2.2, Paint()..color = const Color(0xFFC9B27A));

    final signRect = Rect.fromCenter(
      center: Offset(rect.center.dx, rect.top + 28),
      width: rect.width * 0.55,
      height: 16,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(signRect, const Radius.circular(2)),
      Paint()..color = const Color(0xFF1A140F),
    );
    final builder = TextPainter(
      text: TextSpan(
        text: sign,
        style: const TextStyle(
          color: Color(0xFFE8D7B0),
          fontSize: 9,
          letterSpacing: 1.4,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    builder.paint(canvas, Offset(signRect.center.dx - builder.width / 2, signRect.center.dy - builder.height / 2));
  }

  void _lamp(Canvas canvas, Offset top, double height) {
    canvas.drawRect(
      Rect.fromCenter(center: Offset(top.dx, top.dy + height / 2), width: 5, height: height),
      Paint()..color = const Color(0xFF2A3038),
    );
    canvas.drawCircle(top, 16, Paint()..color = const Color(0x33F0C56A));
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: top, width: 16, height: 20), const Radius.circular(3)),
      Paint()..color = const Color(0xFFF0C56A),
    );
  }

  void _pavement(Canvas canvas, Size size) {
    final top = size.height * 0.56;
    canvas.drawRect(
      Rect.fromLTWH(0, top, size.width, size.height - top),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2A313C), Color(0xFF171C24), Color(0xFF10141A)],
        ).createShader(Rect.fromLTWH(0, top, size.width, size.height - top)),
    );

    final rng = Random(7);
    for (var y = top; y < size.height; y += 16) {
      final row = ((y - top) / 16).floor();
      for (var x = row.isEven ? -8.0 : 8.0; x < size.width; x += 26) {
        final shade = 28 + rng.nextInt(18);
        final stone = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, 23, 13),
          const Radius.circular(3),
        );
        canvas.drawRRect(stone, Paint()..color = Color.fromARGB(255, shade, shade + 4, shade + 10));
        canvas.drawRRect(
          stone,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8
            ..color = const Color(0x66101418),
        );
        if (rng.nextBool()) {
          canvas.drawOval(
            Rect.fromLTWH(x + 4, y + 2, 8, 3),
            Paint()..color = const Color(0x33D6E4F5),
          );
        }
      }
    }
  }

  void _reflections(Canvas canvas, Size size) {
    final top = size.height * 0.56;
    canvas.drawRect(
      Rect.fromLTWH(0, top, size.width, 70),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0x66E0A24A),
            const Color(0x00E0A24A),
          ],
        ).createShader(Rect.fromLTWH(0, top, size.width, 70)),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width * 0.28, size.height * 0.78), width: 90, height: 18),
      Paint()..color = const Color(0x33F0C56A),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width * 0.72, size.height * 0.82), width: 110, height: 16),
      Paint()..color = const Color(0x2AF0C56A),
    );
  }

  void _leaningUmbrella(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width * 0.18, size.height * 0.62);
    canvas.rotate(-0.55);
    final cloth = Path()
      ..moveTo(0, 78)
      ..quadraticBezierTo(-11, 40, -7, 18)
      ..lineTo(7, 18)
      ..quadraticBezierTo(11, 40, 0, 78)
      ..close();
    canvas.drawPath(cloth, Paint()..color = const Color(0xFF1C2A44));
    canvas.drawLine(const Offset(0, 18), const Offset(0, 4), Paint()
      ..color = const Color(0xFF6A4A28)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round);
    canvas.drawArc(const Rect.fromLTWH(-2, -6, 12, 12), pi, pi, false, Paint()
      ..color = const Color(0xFF6A4A28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3);
    canvas.restore();
  }

  void _rain(Canvas canvas, Size size) {
    final drift = reduceMotion ? 0.0 : t;
    final count = reduceMotion ? 36 : 90;
    for (var i = 0; i < count; i++) {
      final x = (i * 53 + drift * 90) % (size.width + 20) - 10;
      final y = (i * 97 + drift * size.height * 1.6) % (size.height + 20) - 10;
      final len = 10.0 + (i % 5) * 2;
      canvas.drawLine(
        Offset(x, y),
        Offset(x - 4, y + len),
        Paint()
          ..color = Color.fromARGB(70 + (i % 40), 210, 224, 240)
          ..strokeWidth = i.isEven ? 1.1 : 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _vignette(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.transparent, const Color(0x9905080E)],
          stops: const [0.55, 1],
        ).createShader(Offset.zero & size),
    );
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
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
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
