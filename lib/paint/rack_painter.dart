import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../game/canopy_color.dart';
import '../theme/lane_palette.dart';

class RackLayout {
  const RackLayout(this.size, this.capacity, {this.bottomPad = 20});

  final Size size;
  final int capacity;
  final double bottomPad;

  double get tubeW => (size.width * 0.62).clamp(28.0, 56.0);
  double get tubeLeft => (size.width - tubeW) / 2;
  double get lipH => max(11.0, tubeW * 0.30);
  double get tubeTop => lipH * 0.62 + 6;
  double get tubeBottom => size.height - bottomPad;
  double get tubeH => max(48.0, tubeBottom - tubeTop);
  double get radius => tubeW / 2;
  double get wall => 2.2;
  double get liquidInset => 3.4;
  double get liquidBottom => tubeBottom - wall;
  double get liquidTopLimit => tubeTop + 5;
  double get layerH => (liquidBottom - liquidTopLimit) / max(1, capacity);

  RRect get body => RRect.fromRectAndCorners(
        Rect.fromLTWH(tubeLeft, tubeTop, tubeW, tubeH),
        bottomLeft: Radius.circular(radius),
        bottomRight: Radius.circular(radius),
        topLeft: const Radius.circular(5),
        topRight: const Radius.circular(5),
      );

  Rect layerRect(int indexFromBottom, {double fill = 1}) {
    final h = layerH * fill;
    final bottom = liquidBottom - indexFromBottom * layerH;
    return Rect.fromLTWH(
      tubeLeft + liquidInset,
      bottom - h,
      tubeW - liquidInset * 2,
      h,
    );
  }

  Offset mouth() => Offset(size.width / 2, tubeTop);
}

class RackPainter extends CustomPainter {
  RackPainter({
    required this.capacity,
    required this.colors,
    required this.sleeved,
    required this.complete,
    required this.locked,
    required this.selected,
    required this.hintGlow,
    required this.shake,
    required this.colorMarks,
    this.drainCount = 0,
    this.drainT = 0,
    this.fillCount = 0,
    this.fillT = 1,
    this.fillColor,
    this.bottomPad = 20,
    this.tilt = 0,
    this.surfaceWobble = 0,
  });

  final int capacity;
  final List<CanopyColor?> colors;
  final List<bool> sleeved;
  final bool complete;
  final bool locked;
  final bool selected;
  final bool hintGlow;
  final double shake;
  final bool colorMarks;
  final int drainCount;
  final double drainT;
  final int fillCount;
  final double fillT;
  final CanopyColor? fillColor;
  final double bottomPad;
  final double tilt;
  final double surfaceWobble;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(shake, 0);

    final layout = RackLayout(size, capacity, bottomPad: bottomPad);
    final body = layout.body;
    final rim = selected
        ? const Color(0xFF5EE7FF)
        : hintGlow
            ? const Color(0xFFFFC56B)
            : complete
                ? const Color(0xFFE8F4FF)
                : const Color(0xFFE8EEF4);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height - 12),
        width: layout.tubeW * 0.78,
        height: 8,
      ),
      Paint()..color = const Color(0x55000000),
    );

    if (selected || hintGlow) {
      canvas.drawRRect(
        body.inflate(3.5),
        Paint()
          ..color = rim.withValues(alpha: 0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }

    canvas.drawRRect(body, Paint()..color = const Color(0xFF12181E));

    canvas.save();
    canvas.clipRRect(body);
    if (tilt.abs() > 0.01) {
      final center = Offset(size.width / 2, layout.tubeTop + layout.tubeH / 2);
      canvas.translate(center.dx, center.dy);
      canvas.rotate(-tilt);
      canvas.translate(-center.dx, -center.dy);
    }
    _paintLiquid(canvas, layout);
    canvas.restore();

    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = selected ? 2.8 : 2.15
        ..color = rim,
    );

    final lip = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width / 2, layout.tubeTop),
        width: layout.tubeW + 10,
        height: layout.lipH,
      ),
      Radius.circular(layout.lipH / 2),
    );
    canvas.drawRRect(lip, Paint()..color = const Color(0xFF171E26));
    canvas.drawRRect(
      lip,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = selected ? 2.6 : 2.1
        ..color = rim,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          layout.tubeLeft + layout.tubeW * 0.18,
          layout.tubeTop + 12,
          max(3.0, layout.tubeW * 0.09),
          layout.tubeH * 0.58,
        ),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0x66FFFFFF),
    );

    if (locked) {
      canvas.drawRRect(body, Paint()..color = const Color(0xAA10161C));
      final c = Offset(size.width / 2, layout.tubeTop + layout.tubeH * 0.48);
      canvas.drawCircle(c, 8, Paint()..color = LanePalette.gold);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c.translate(0, 9), width: 14, height: 10),
          const Radius.circular(2),
        ),
        Paint()..color = LanePalette.gold,
      );
    }

    canvas.restore();
  }

  void _paintLiquid(Canvas canvas, RackLayout layout) {
    final layers = <_Layer>[];
    for (var i = 0; i < colors.length; i++) {
      final color = colors[i];
      if (color == null) continue;
      layers.add(_Layer(color, sleeved[i], 1));
    }
    for (var i = 0; i < fillCount; i++) {
      layers.add(_Layer(fillColor ?? CanopyColor.teal, false, i == fillCount - 1 ? fillT : 1));
    }
    if (drainCount > 0 && layers.isNotEmpty) {
      var left = drainCount * drainT.clamp(0.0, 1.0);
      for (var i = layers.length - 1; i >= 0 && left > 0; i--) {
        final take = min(layers[i].fill, left);
        layers[i] = _Layer(layers[i].color, layers[i].sleeved, layers[i].fill - take);
        left -= take;
      }
    }

    final bands = <_Band>[];
    for (final layer in layers) {
      if (layer.fill <= 0.01) continue;
      if (bands.isNotEmpty &&
          bands.last.color == layer.color &&
          bands.last.sleeved == layer.sleeved &&
          bands.last.fill >= 0.999 &&
          layer.fill >= 0.999) {
        bands.last.units += layer.fill;
      } else {
        bands.add(_Band(layer.color, layer.sleeved, layer.fill));
      }
    }

    var cursor = 0.0;
    for (var i = 0; i < bands.length; i++) {
      final band = bands[i];
      final top = i == bands.length - 1;
      final bottom = layout.liquidBottom - cursor * layout.layerH;
      final height = band.units * layout.layerH;
      final rect = Rect.fromLTWH(
        layout.tubeLeft + layout.liquidInset,
        bottom - height,
        layout.tubeW - layout.liquidInset * 2,
        height,
      );
      _drawBand(canvas, rect, band, isTop: top);
      cursor += band.units;
    }
  }

  void _drawBand(Canvas canvas, Rect rect, _Band band, {required bool isTop}) {
    if (rect.height <= 0.4) return;
    final base = band.sleeved ? const Color(0xFF8B909A) : LanePalette.canopy(band.color);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Color.lerp(base, Colors.white, 0.22)!,
          base,
          Color.lerp(base, Colors.black, 0.16)!,
        ],
        stops: const [0.0, 0.42, 1.0],
      ).createShader(rect);

    if (isTop) {
      final path = Path()
        ..moveTo(rect.left, rect.bottom)
        ..lineTo(rect.left, rect.top + min(6.0, rect.height * 0.35))
        ..quadraticBezierTo(
          rect.center.dx,
          rect.top - min(5.0, rect.height * 0.28),
          rect.right,
          rect.top + min(6.0, rect.height * 0.35),
        )
        ..lineTo(rect.right, rect.bottom)
        ..close();
      canvas.drawPath(path, paint);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(rect.center.dx, rect.top + 3.5 + surfaceWobble),
          width: rect.width,
          height: min(9.0, rect.height),
        ),
        Paint()..color = Color.lerp(base, Colors.white, 0.34)!.withValues(alpha: 0.55),
      );
    } else {
      canvas.drawRect(rect, paint);
    }

    if (band.sleeved) {
      final q = TextPainter(
        text: TextSpan(
          text: '?',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.88),
            fontSize: min(22, rect.height * 0.55),
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      q.paint(canvas, Offset(rect.center.dx - q.width / 2, rect.center.dy - q.height / 2));
    } else if (colorMarks && rect.height > 12) {
      canvas.drawCircle(rect.center, 2.2, Paint()..color = Colors.white.withValues(alpha: 0.7));
    }
  }

  @override
  bool shouldRepaint(covariant RackPainter oldDelegate) => true;
}

class _Layer {
  const _Layer(this.color, this.sleeved, this.fill);
  final CanopyColor color;
  final bool sleeved;
  final double fill;
}

class _Band {
  _Band(this.color, this.sleeved, this.fill);
  final CanopyColor color;
  final bool sleeved;
  double fill;
  double get units => fill;
  set units(double value) => fill = value;
}

class PourStreamPainter extends CustomPainter {
  PourStreamPainter({
    required this.from,
    required this.to,
    required this.color,
    required this.t,
  });

  final Offset from;
  final Offset to;
  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0.02 || t >= 0.98) return;
    final fade = t < 0.10 ? t / 0.10 : (t > 0.86 ? (1 - t) / 0.14 : 1.0);
    final fall = 18 + (to - from).distance * 0.06;
    final mid = Offset(
      from.dx + (to.dx - from.dx) * 0.42,
      max(from.dy, to.dy) + fall,
    );
    final path = Path()
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo(mid.dx, mid.dy, to.dx, to.dy + 4);
    final width = 5.5 + 3.5 * sin(t * pi);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.94 * fade),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * 0.38
        ..strokeCap = StrokeCap.round
        ..color = Color.lerp(color, Colors.white, 0.38)!.withValues(alpha: 0.5 * fade),
    );
    canvas.drawCircle(
      Offset(to.dx, to.dy + 5),
      3.2 + 1.4 * sin(t * pi * 2),
      Paint()..color = color.withValues(alpha: 0.7 * fade),
    );
  }

  @override
  bool shouldRepaint(covariant PourStreamPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.from != from || oldDelegate.to != to;
}
