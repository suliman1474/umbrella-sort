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

    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.22, size.height * 0.18, size.width * 0.56, size.height * 0.74),
      const Radius.circular(12),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFF2A3038));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.28, size.height * 0.22, size.width * 0.44, size.height * 0.66),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFF14181E),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = hintGlow ? LanePalette.gold : const Color(0xFF6A7180),
    );

    final rim = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.18),
      width: size.width * 0.66,
      height: 14,
    );
    canvas.drawOval(rim, Paint()..color = const Color(0xFF4A515C));
    canvas.drawOval(
      rim.deflate(3),
      Paint()..color = emptyGlow ? const Color(0x99F4E8D4) : const Color(0xFF10141A),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.14, size.height * 0.90, size.width * 0.72, 10),
        const Radius.circular(4),
      ),
      Paint()..color = LanePalette.wood,
    );

    final count = colors.length;
    final innerBottom = size.height * 0.86;
    final innerTop = size.height * 0.24;
    final usable = innerBottom - innerTop;
    final step = usable / (capacity + 0.35);
    final umbrellaH = step * 1.35;

    for (var i = 0; i < count; i++) {
      if (heldHiddenTop && i == count - 1) continue;
      final color = colors[i];
      if (color == null) continue;
      final isTop = i == count - 1;
      if (complete && isTop && openT > 0.2) continue;
      final tipY = innerBottom - i * step * 0.78;
      _closedUmbrella(
        canvas,
        Offset(size.width / 2, tipY),
        Size(size.width * 0.34, umbrellaH),
        color,
        sleeved: sleeved[i],
        dark: !isTop,
      );
    }

    if (complete && count > 0 && openT > 0) {
      _openCanopy(
        canvas,
        Offset(size.width / 2, size.height * 0.16),
        size.width * (0.42 + 0.38 * openT),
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
        Offset(size.width * 0.22, size.height * 0.2),
        Offset(size.width * 0.78, size.height * 0.28),
        chain,
      );
      canvas.drawCircle(Offset(size.width / 2, size.height * 0.24), 7, Paint()..color = LanePalette.gold);
    }

    canvas.restore();
  }

  void _closedUmbrella(
    Canvas canvas,
    Offset tip,
    Size size,
    CanopyColor color, {
    required bool sleeved,
    required bool dark,
  }) {
    final canopy = sleeved ? LanePalette.paper : LanePalette.canopy(color);
    final shade = dark ? 0.78 : 1.0;
    final fill = Color.lerp(Colors.black, canopy, shade)!;
    final top = tip.dy - size.height;
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..cubicTo(
        tip.dx - size.width * 0.62,
        tip.dy - size.height * 0.28,
        tip.dx - size.width * 0.58,
        top + size.height * 0.42,
        tip.dx - size.width * 0.16,
        top + size.height * 0.22,
      )
      ..lineTo(tip.dx + size.width * 0.16, top + size.height * 0.22)
      ..cubicTo(
        tip.dx + size.width * 0.58,
        top + size.height * 0.42,
        tip.dx + size.width * 0.62,
        tip.dy - size.height * 0.28,
        tip.dx,
        tip.dy,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = fill);

    final seam = Paint()
      ..color = Colors.black.withValues(alpha: 0.18)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(tip.dx, top + size.height * 0.24), Offset(tip.dx, tip.dy - 2), seam);

    if (sleeved) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(tip.dx, top + size.height * 0.28),
            width: size.width * 0.55,
            height: 8,
          ),
          const Radius.circular(3),
        ),
        Paint()..color = LanePalette.paperEdge,
      );
    } else {
      final wrap = Paint()
        ..color = LanePalette.wrap(color)
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(tip.dx, top + size.height * 0.22), Offset(tip.dx, top + 6), wrap);
      canvas.drawArc(
        Rect.fromCircle(center: Offset(tip.dx + 5, top + 6), radius: 5),
        pi,
        pi,
        false,
        wrap,
      );
      if (colorMarks) {
        canvas.drawCircle(Offset(tip.dx, top + 12), 2.1, Paint()..color = LanePalette.cream);
      }
    }
  }

  void _openCanopy(Canvas canvas, Offset hub, double radius, CanopyColor color, double t) {
    final rect = Rect.fromCenter(center: hub, width: radius * 2, height: radius * 1.15 * t);
    canvas.drawArc(rect, pi, pi, true, Paint()..color = LanePalette.canopy(color));
    canvas.drawArc(
      rect,
      pi,
      pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.35),
    );
    final rib = Paint()
      ..color = const Color(0xFFD8CBB4)
      ..strokeWidth = 1.2;
    for (var i = 0; i <= 6; i++) {
      final a = pi + (pi * i / 6);
      canvas.drawLine(hub, Offset(hub.dx + cos(a) * radius, hub.dy + sin(a) * radius * 0.55 * t), rib);
    }
    canvas.drawLine(
      hub,
      Offset(hub.dx, hub.dy + radius * 0.9),
      Paint()
        ..color = const Color(0xFF8A8174)
        ..strokeWidth = 2.4,
    );
  }

  @override
  bool shouldRepaint(covariant RackPainter oldDelegate) => true;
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
    canvas.translate(size.width / 2, 8 + (1 - lift) * 16);
    canvas.rotate(-0.18 * lift);
    final painter = RackPainter(
      capacity: 1,
      colors: [color],
      sleeved: const [false],
      complete: false,
      locked: false,
      emptyGlow: false,
      hintGlow: false,
      shake: 0,
      openT: 0,
      colorMarks: colorMarks,
      heldHiddenTop: false,
    );
    painter._closedUmbrella(
      canvas,
      Offset(0, size.height - 10),
      Size(28, size.height - 18),
      color,
      sleeved: false,
      dark: false,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant HeldUmbrellaPainter oldDelegate) =>
      oldDelegate.lift != lift || oldDelegate.color != color;
}
