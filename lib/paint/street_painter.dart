import 'package:material_ui/material_ui.dart';

class StreetPainter extends CustomPainter {
  StreetPainter({required this.t, required this.reduceMotion, this.dim = 0});

  final double t;
  final bool reduceMotion;
  final double dim;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF0C1216),
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: [const Color(0x221C2A33), const Color(0x000C1216)],
          stops: const [0.0, 1],
        ).createShader(Rect.fromCircle(center: Offset(size.width / 2, size.height * 0.38), radius: size.shortestSide * 0.72)),
    );

    if (dim > 0) {
      canvas.drawRect(Offset.zero & size, Paint()..color = Color.fromRGBO(4, 6, 10, dim));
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
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 10));
    if (!widget.reduceMotion) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant RainLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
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
