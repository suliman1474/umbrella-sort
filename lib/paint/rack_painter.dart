import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../game/canopy_color.dart';
import '../theme/lane_palette.dart';

class RackPainter extends CustomPainter {
  RackPainter({
    required this.capacity,
    required this.colors,
    required this.sleeved,
    required this.complete,
    required this.locked,
    required this.emptyGlow,
    required this.hintGlow,
    required this.shake,
    required this.openT,
    required this.colorMarks,
    required this.heldHiddenTop,
  });

  final int capacity;
  final List<CanopyColor?> colors;
  final List<bool> sleeved;
  final bool complete;
  final bool locked;
  final bool emptyGlow;
  final bool hintGlow;
  final double shake;
  final double openT;
  final bool colorMarks;
  final bool heldHiddenTop;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(shake, 0);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.95),
        width: size.width * 0.82,
        height: 11,
      ),
      Paint()..color = const Color(0x99000000),
    );

    _backIron(canvas, size);

    final count = colors.length;
    final floor = size.height * 0.84;
    final step = size.height * 0.125;
    final umbrellaH = size.height * 0.40;
    final umbrellaW = size.width * 0.70;

    for (var i = 0; i < count; i++) {
      if (heldHiddenTop && i == count - 1) continue;
      final color = colors[i];
      if (color == null) continue;
      final isTop = i == count - 1;
      if (complete && isTop && openT > 0.15) continue;
      drawClosedUmbrella(
        canvas,
        Offset(size.width / 2, floor - i * step),
        Size(umbrellaW, umbrellaH),
        color,
        sleeved: sleeved[i],
        dark: !isTop,
        colorMarks: colorMarks,
      );
    }

    _frontIron(canvas, size);

    if (complete && count > 0 && openT > 0) {
      drawOpenCanopy(
        canvas,
        Offset(size.width / 2, size.height * 0.18),
        size.width * (0.62 + 0.48 * openT),
        colors.last!,
        openT,
      );
    }

    if (locked) {
      final chain = Paint()
        ..color = const Color(0xFFC9B27A)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(size.width * 0.18, size.height * 0.22),
        Offset(size.width * 0.82, size.height * 0.30),
        chain,
      );
      canvas.drawCircle(Offset(size.width / 2, size.height * 0.27), 7, Paint()..color = LanePalette.gold);
    }

    canvas.restore();
  }

  Color get _iron => hintGlow ? const Color(0xFFC4A46A) : const Color(0xFF6A7380);
  Color get _ironDark => hintGlow ? const Color(0xFF8A7344) : const Color(0xFF2C333C);

  void _backIron(Canvas canvas, Size size) {
    final post = Paint()
      ..color = _ironDark
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(size.width * 0.20, size.height * 0.22),
      Offset(size.width * 0.26, size.height * 0.88),
      post,
    );
    canvas.drawLine(
      Offset(size.width * 0.80, size.height * 0.22),
      Offset(size.width * 0.74, size.height * 0.88),
      post,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.78),
        width: size.width * 0.50,
        height: 18,
      ),
      0.2,
      pi - 0.4,
      false,
      post..strokeWidth = 2.4,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.14, size.height * 0.88, size.width * 0.72, 11),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF3A2A1C),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.88),
        width: size.width * 0.70,
        height: 13,
      ),
      Paint()..color = _iron,
    );

    final rim = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.20),
      width: size.width * 0.62,
      height: 16,
    );
    canvas.drawOval(rim, Paint()..color = _iron);
    canvas.drawOval(
      rim.deflate(3.2),
      Paint()..color = emptyGlow ? const Color(0xBBF4E8D4) : const Color(0xFF10141A),
    );
  }

  void _frontIron(Canvas canvas, Size size) {
    final iron = Paint()
      ..color = _iron
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(size.width * 0.24, size.height * 0.24),
      Offset(size.width * 0.30, size.height * 0.86),
      iron,
    );
    canvas.drawLine(
      Offset(size.width * 0.76, size.height * 0.24),
      Offset(size.width * 0.70, size.height * 0.86),
      iron,
    );

    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width * 0.16, size.height * 0.26), radius: 9),
      -0.2,
      3.6,
      false,
      iron..strokeWidth = 2.2,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width * 0.84, size.height * 0.26), radius: 9),
      2.6,
      3.6,
      false,
      iron,
    );

    final band = Paint()
      ..color = _iron
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.62),
        width: size.width * 0.52,
        height: 16,
      ),
      0.15,
      pi - 0.3,
      false,
      band,
    );
  }

  @override
  bool shouldRepaint(covariant RackPainter oldDelegate) => true;
}

void drawClosedUmbrella(
  Canvas canvas,
  Offset tip,
  Size size,
  CanopyColor color, {
  required bool sleeved,
  required bool dark,
  required bool colorMarks,
}) {
  final canopy = sleeved ? const Color(0xFFE6D3B0) : LanePalette.canopy(color);
  final shade = dark ? 0.72 : 1.0;
  final fill = Color.lerp(const Color(0xFF1A120C), canopy, shade)!;
  final clothTop = tip.dy - size.height * 0.72;
  final belly = tip.dy - size.height * 0.40;
  final half = size.width * 0.50;

  canvas.drawOval(
    Rect.fromCenter(center: Offset(tip.dx + 1.5, tip.dy + 1.5), width: 9, height: 4),
    Paint()..color = const Color(0x77000000),
  );

  final cloth = Path()
    ..moveTo(tip.dx, tip.dy)
    ..cubicTo(tip.dx - half * 0.22, tip.dy - size.height * 0.10, tip.dx - half * 0.92, belly + 4, tip.dx - half * 0.88, clothTop + 14)
    ..quadraticBezierTo(tip.dx - half * 0.40, clothTop - 1, tip.dx, clothTop + 2)
    ..quadraticBezierTo(tip.dx + half * 0.40, clothTop - 1, tip.dx + half * 0.88, clothTop + 14)
    ..cubicTo(tip.dx + half * 0.92, belly + 4, tip.dx + half * 0.22, tip.dy - size.height * 0.10, tip.dx, tip.dy)
    ..close();
  canvas.drawPath(cloth, Paint()..color = fill);

  final shine = Path()
    ..moveTo(tip.dx - half * 0.18, tip.dy - 8)
    ..cubicTo(tip.dx - half * 0.55, belly, tip.dx - half * 0.42, clothTop + 16, tip.dx - half * 0.12, clothTop + 8)
    ..cubicTo(tip.dx - half * 0.08, belly, tip.dx - half * 0.10, tip.dy - 10, tip.dx - half * 0.18, tip.dy - 8)
    ..close();
  canvas.drawPath(shine, Paint()..color = Colors.white.withValues(alpha: sleeved ? 0.20 : 0.18));

  final seam = Paint()
    ..color = Colors.black.withValues(alpha: 0.25)
    ..strokeWidth = 1.05;
  canvas.drawLine(Offset(tip.dx, clothTop + 4), Offset(tip.dx, tip.dy - 3), seam);
  canvas.drawLine(Offset(tip.dx - half * 0.42, belly), Offset(tip.dx, tip.dy - 2), seam);
  canvas.drawLine(Offset(tip.dx + half * 0.42, belly), Offset(tip.dx, tip.dy - 2), seam);

  canvas.drawCircle(tip, 2.3, Paint()..color = const Color(0xFFC5BDB0));

  if (sleeved) {
    final wrap = RRect.fromRectAndRadius(
      Rect.fromLTRB(tip.dx - half * 0.78, clothTop + 2, tip.dx + half * 0.78, belly + 10),
      const Radius.circular(4),
    );
    canvas.drawRRect(wrap, Paint()..color = const Color(0xFFE8D7B4));
    canvas.drawRRect(
      wrap,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFCDB892)
        ..strokeWidth = 1.1,
    );
    canvas.drawLine(
      Offset(tip.dx - 11, clothTop + 16),
      Offset(tip.dx + 11, clothTop + 16),
      Paint()
        ..color = const Color(0xFF8A6A3A)
        ..strokeWidth = 1.7,
    );
    canvas.drawCircle(Offset(tip.dx, clothTop + 16), 2.2, Paint()..color = const Color(0xFF8A6A3A));
  } else {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(tip.dx, clothTop + 10), width: size.width * 0.46, height: 9),
        const Radius.circular(2),
      ),
      Paint()..color = LanePalette.wrap(color),
    );
    canvas.drawLine(
      Offset(tip.dx - size.width * 0.18, clothTop + 10),
      Offset(tip.dx + size.width * 0.18, clothTop + 10),
      Paint()
        ..color = const Color(0x66F4E8D4)
        ..strokeWidth = 1,
    );
    if (colorMarks) {
      _stitch(canvas, Offset(tip.dx, clothTop + 8), color);
    }
  }

  final handle = Paint()
    ..color = const Color(0xFF7A542E)
    ..strokeWidth = 3.6
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  final handleTop = tip.dy - size.height;
  canvas.drawLine(Offset(tip.dx, clothTop + 2), Offset(tip.dx, handleTop + 10), handle);
  canvas.drawArc(
    Rect.fromCircle(center: Offset(tip.dx + 7, handleTop + 10), radius: 7),
    pi * 0.95,
    pi * 1.15,
    false,
    handle,
  );
  canvas.drawCircle(Offset(tip.dx, clothTop + 2), 2.4, Paint()..color = const Color(0xFF5A3A1C));
}

void _stitch(Canvas canvas, Offset center, CanopyColor color) {
  final paint = Paint()
    ..color = LanePalette.cream
    ..strokeWidth = 1.2
    ..style = PaintingStyle.stroke;
  switch (color) {
    case CanopyColor.cherry:
      canvas.drawLine(Offset(center.dx - 6, center.dy), Offset(center.dx + 6, center.dy), paint..strokeWidth = 2.4);
    case CanopyColor.marigold:
      canvas.drawLine(Offset(center.dx - 6, center.dy - 2), Offset(center.dx + 6, center.dy - 2), paint);
      canvas.drawLine(Offset(center.dx - 6, center.dy + 2), Offset(center.dx + 6, center.dy + 2), paint);
    case CanopyColor.leaf:
      canvas.drawCircle(Offset(center.dx - 4, center.dy), 1.4, paint);
      canvas.drawCircle(center, 1.4, paint);
      canvas.drawCircle(Offset(center.dx + 4, center.dy), 1.4, paint);
    case CanopyColor.teal:
      final chevron = Path()
        ..moveTo(center.dx - 5, center.dy + 2)
        ..lineTo(center.dx, center.dy - 2)
        ..lineTo(center.dx + 5, center.dy + 2);
      canvas.drawPath(chevron, paint);
    case CanopyColor.cobalt:
      canvas.drawLine(Offset(center.dx - 5, center.dy - 2), Offset(center.dx - 5, center.dy + 2), paint);
      canvas.drawLine(Offset(center.dx, center.dy - 2), Offset(center.dx, center.dy + 2), paint);
      canvas.drawLine(Offset(center.dx + 5, center.dy - 2), Offset(center.dx + 5, center.dy + 2), paint);
    case CanopyColor.violet:
      canvas.drawCircle(Offset(center.dx - 4, center.dy), 1.1, Paint()..color = LanePalette.cream);
      canvas.drawCircle(center, 1.1, Paint()..color = LanePalette.cream);
      canvas.drawCircle(Offset(center.dx + 4, center.dy), 1.1, Paint()..color = LanePalette.cream);
    case CanopyColor.cream:
      break;
    case CanopyColor.ink:
      canvas.drawLine(Offset(center.dx - 6, center.dy), Offset(center.dx + 6, center.dy), paint);
  }
}

void drawOpenCanopy(Canvas canvas, Offset hub, double radius, CanopyColor color, double t) {
  final canopy = LanePalette.canopy(color);
  final path = Path();
  const ribs = 8;
  for (var i = 0; i <= ribs; i++) {
    final a = pi + pi * i / ribs;
    final x = hub.dx + cos(a) * radius;
    final y = hub.dy + sin(a) * radius * 0.48 * t;
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      final midA = pi + pi * (i - 0.5) / ribs;
      path.quadraticBezierTo(
        hub.dx + cos(midA) * radius * 1.06,
        hub.dy + sin(midA) * radius * 0.58 * t,
        x,
        y,
      );
    }
  }
  path.lineTo(hub.dx, hub.dy);
  path.close();
  canvas.drawPath(path, Paint()..color = canopy);
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = Colors.white.withValues(alpha: 0.30),
  );
  final rib = Paint()
    ..color = const Color(0xFFE8DCC4)
    ..strokeWidth = 1.15;
  for (var i = 0; i <= ribs; i++) {
    final a = pi + pi * i / ribs;
    canvas.drawLine(
      hub,
      Offset(hub.dx + cos(a) * radius, hub.dy + sin(a) * radius * 0.48 * t),
      rib,
    );
  }
  canvas.drawCircle(hub, 3.2, Paint()..color = const Color(0xFFD8CBB4));
  final shaft = Paint()
    ..color = const Color(0xFF7A542E)
    ..strokeWidth = 2.8
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  canvas.drawLine(hub, Offset(hub.dx, hub.dy + radius * 0.72), shaft);
  canvas.drawArc(
    Rect.fromCircle(center: Offset(hub.dx + 6, hub.dy + radius * 0.72), radius: 6),
    pi,
    pi,
    false,
    shaft,
  );
}

class HeldUmbrellaPainter extends CustomPainter {
  HeldUmbrellaPainter({
    required this.color,
    required this.lift,
    required this.colorMarks,
  });

  final CanopyColor color;
  final double lift;
  final bool colorMarks;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, 4 + (1 - lift) * 12);
    canvas.rotate(-0.28 * lift);
    drawClosedUmbrella(
      canvas,
      Offset(0, size.height - 6),
      Size(42, size.height - 10),
      color,
      sleeved: false,
      dark: false,
      colorMarks: colorMarks,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant HeldUmbrellaPainter oldDelegate) =>
      oldDelegate.lift != lift || oldDelegate.color != color;
}
