import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../game/attempt.dart';
import '../../game/canopy_color.dart';
import '../../paint/rack_painter.dart';
import '../../theme/lane_palette.dart';

class BoardView extends StatefulWidget {
  const BoardView({
    super.key,
    required this.attempt,
    required this.colorMarks,
    required this.reduceMotion,
    required this.openT,
    required this.shakeRack,
    required this.shakeT,
    required this.onRackTap,
    required this.onPavementTap,
    this.shakeAll = false,
  });

  final Attempt attempt;
  final bool colorMarks;
  final bool reduceMotion;
  final double openT;
  final int? shakeRack;
  final double shakeT;
  final bool shakeAll;
  final void Function(int index) onRackTap;
  final VoidCallback onPavementTap;

  @override
  State<BoardView> createState() => _BoardViewState();
}

class _BoardViewState extends State<BoardView> with TickerProviderStateMixin {
  static const _liftPx = 22.0;
  static const _pourMs = 460;

  final GlobalKey _stackKey = GlobalKey();
  List<GlobalKey> _rackKeys = [];
  final List<AnimationController> _lifts = [];
  final List<int> _tapQueue = [];
  final List<_ActivePour> _pours = [];
  final List<_ActivePour> _waitingPours = [];
  int _pourSeq = 0;
  int _seenMoves = 0;
  int? _activePointer;

  Attempt get attempt => widget.attempt;

  @override
  void initState() {
    super.initState();
    _seenMoves = attempt.moveCount;
    _syncKeys();
    _syncLifts();
  }

  @override
  void didUpdateWidget(covariant BoardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncKeys();
    if (attempt.moveCount < _seenMoves || attempt.board.racks.length != _rackKeys.length) {
      _clearPours();
    }
    _seenMoves = attempt.moveCount;
    _syncLifts();
  }

  @override
  void dispose() {
    _clearPours();
    for (final lift in _lifts) {
      lift.dispose();
    }
    super.dispose();
  }

  void _syncKeys() {
    final count = attempt.board.racks.length;
    if (_rackKeys.length != count) {
      _rackKeys = List<GlobalKey>.generate(count, (_) => GlobalKey());
    }
    while (_lifts.length < count) {
      final lift = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 170),
        reverseDuration: const Duration(milliseconds: 150),
      );
      lift.addListener(() {
        if (mounted) setState(() {});
      });
      _lifts.add(lift);
    }
    while (_lifts.length > count) {
      _lifts.removeLast().dispose();
    }
  }

  void _clearPours() {
    final all = [..._pours, ..._waitingPours];
    _pours.clear();
    _waitingPours.clear();
    for (final pour in all) {
      pour.controller.dispose();
    }
  }

  double _liftT(int index) {
    if (index < 0 || index >= _lifts.length) return 0;
    return Curves.easeOutCubic.transform(_lifts[index].value);
  }

  void _syncLifts() {
    _syncKeys();
    for (var i = 0; i < _lifts.length; i++) {
      final shouldLift = attempt.heldFrom == i && _pourFrom(i) == null;
      final lift = _lifts[i];
      if (widget.reduceMotion) {
        lift.value = shouldLift ? 1 : 0;
        continue;
      }
      if (shouldLift) {
        if (lift.status != AnimationStatus.forward && lift.value < 1) {
          lift.forward();
        }
      } else if (lift.status != AnimationStatus.reverse && lift.value > 0) {
        lift.reverse();
      }
    }
  }

  void _handleRack(int index) {
    _tapQueue.add(index);
    _flushTaps();
  }

  void _handlePavement() {
    _tapQueue.add(-1);
    _flushTaps();
  }

  void _onPointerDown(PointerDownEvent event) {
    if (_activePointer != null) return;
    _activePointer = event.pointer;
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null || !stackBox.hasSize) {
      _activePointer = null;
      return;
    }
    final local = stackBox.globalToLocal(event.position);
    for (var i = 0; i < _rackKeys.length; i++) {
      final rect = _rackRect(i);
      if (rect == null) continue;
      final hit = Rect.fromLTRB(rect.left - 4, rect.top - _liftPx - 6, rect.right + 4, rect.bottom + 4);
      if (hit.contains(local)) {
        _handleRack(i);
        return;
      }
    }
    _handlePavement();
  }

  void _onPointerEnd(PointerEvent event) {
    if (_activePointer == event.pointer) _activePointer = null;
  }

  void _flushTaps() {
    while (_tapQueue.isNotEmpty) {
      final tap = _tapQueue.removeAt(0);
      final fromBefore = attempt.heldFrom;
      final movesBefore = attempt.moveCount;
      if (tap < 0) {
        widget.onPavementTap();
      } else {
        widget.onRackTap(tap);
      }
      if (!mounted) return;
      if (fromBefore != null &&
          attempt.heldFrom == null &&
          attempt.moveCount > movesBefore &&
          attempt.moves.isNotEmpty) {
        final move = attempt.moves.last;
        final dest = attempt.board.racks[move.to];
        _releaseTubes(move.from, move.to);
        _enqueuePour(move.from, move.to, attempt.lastPourCount, dest.top?.color);
      }
    }
    _syncLifts();
    if (mounted) setState(() {});
  }

  void _enqueuePour(int from, int to, int count, CanopyColor? color) {
    if (widget.reduceMotion || count <= 0 || color == null) return;
    final pour = _ActivePour(
      id: ++_pourSeq,
      from: from,
      to: to,
      count: count,
      color: color,
      startLift: _liftT(from),
      controller: AnimationController(vsync: this, duration: const Duration(milliseconds: _pourMs)),
    );
    pour.controller.addListener(() {
      if (mounted) setState(() {});
    });
    if (_canStart(pour)) {
      _startPour(pour);
    } else {
      _waitingPours.add(pour);
    }
  }

  bool _busy(int tube) {
    return _pours.any((pour) => pour.from == tube || pour.to == tube);
  }

  bool _canStart(_ActivePour pour) {
    if (_pours.length >= 3) return false;
    return !_busy(pour.from) && !_busy(pour.to);
  }

  void _startPour(_ActivePour pour) {
    _pours.add(pour);
    pour.controller.forward().whenComplete(() {
      if (!_pours.remove(pour)) return;
      pour.controller.dispose();
      if (!mounted) return;
      _promoteWaiting();
      _syncLifts();
      setState(() {});
    });
  }

  void _promoteWaiting() {
    for (var i = 0; i < _waitingPours.length;) {
      final next = _waitingPours[i];
      if (_canStart(next)) {
        _waitingPours.removeAt(i);
        next.startLift = _liftT(next.from);
        _startPour(next);
      } else {
        i++;
      }
    }
  }

  bool _involves(_ActivePour pour, int tube) => pour.from == tube || pour.to == tube;

  void _snapFinish(_ActivePour pour) {
    pour.controller.stop();
    if (_pours.remove(pour)) {
      pour.controller.dispose();
    }
  }

  void _releaseTubes(int from, int to) {
    for (final pour in List<_ActivePour>.of(_pours)) {
      if (_involves(pour, from) || _involves(pour, to)) {
        _snapFinish(pour);
      }
    }
    for (var i = 0; i < _waitingPours.length;) {
      final waiting = _waitingPours[i];
      if (_involves(waiting, from) || _involves(waiting, to)) {
        _waitingPours.removeAt(i);
        waiting.controller.dispose();
      } else {
        i++;
      }
    }
    _promoteWaiting();
  }

  Rect? _rackRect(int index) {
    if (index < 0 || index >= _rackKeys.length) return null;
    final rackBox = _rackKeys[index].currentContext?.findRenderObject() as RenderBox?;
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (rackBox == null || stackBox == null || !rackBox.hasSize || !stackBox.hasSize) {
      return null;
    }
    final origin = rackBox.localToGlobal(Offset.zero, ancestor: stackBox);
    return origin & rackBox.size;
  }

  Offset _rotateDelta(Offset delta, double angle) {
    return Offset(
      delta.dx * cos(angle) - delta.dy * sin(angle),
      delta.dx * sin(angle) + delta.dy * cos(angle),
    );
  }

  _PourFrame _frame(_ActivePour pour, Rect from, Rect to) {
    final t = pour.controller.value;
    final dir = to.center.dx >= from.center.dx ? 1.0 : -1.0;
    final lifted = from.shift(Offset(0, -_liftPx * max(pour.startLift, 0.72)));
    final tilt = dir * 1.22;
    final fromLayout = RackLayout(from.size, attempt.board.capacity);
    final toLayout = RackLayout(to.size, attempt.board.capacity);
    final centerLocal = Offset(from.width / 2, from.height / 2);
    final rotatedMouth = _rotateDelta(fromLayout.mouth() - centerLocal, tilt);
    final targetMouth = to.topLeft + toLayout.mouth() + Offset(-dir * 2, -16);
    final pourCenter = targetMouth - rotatedMouth;
    final pourRect = (pourCenter - centerLocal) & from.size;
    final start = from.shift(Offset(0, -_liftPx * pour.startLift));

    Offset origin;
    double angle;
    double drainT = 0;
    double fillT = 0;
    double streamT = 0;

    if (t < 0.16) {
      final u = Curves.easeOutCubic.transform(t / 0.16);
      origin = Offset.lerp(start.topLeft, lifted.topLeft, u)!;
      angle = 0;
    } else if (t < 0.38) {
      final u = Curves.easeInOutCubic.transform((t - 0.16) / 0.22);
      origin = Offset.lerp(lifted.topLeft, pourRect.topLeft, u)!;
      angle = tilt * u;
    } else if (t < 0.74) {
      origin = pourRect.topLeft;
      angle = tilt;
      final u = Curves.easeInOut.transform((t - 0.38) / 0.36);
      drainT = u;
      fillT = Curves.easeOut.transform(u);
      streamT = u;
    } else if (t < 0.88) {
      final u = Curves.easeInOutCubic.transform((t - 0.74) / 0.14);
      origin = Offset.lerp(pourRect.topLeft, lifted.topLeft, u)!;
      angle = tilt * (1 - u);
      drainT = 1;
      fillT = 1;
    } else {
      final u = Curves.easeInCubic.transform((t - 0.88) / 0.12);
      origin = Offset.lerp(lifted.topLeft, from.topLeft, u)!;
      angle = 0;
      drainT = 1;
      fillT = 1;
    }

    return _PourFrame(
      origin: origin,
      size: from.size,
      angle: angle,
      drainT: drainT,
      fillT: fillT,
      streamT: streamT,
    );
  }

  Offset _rotatedMouth(Offset origin, Size size, double angle) {
    final layout = RackLayout(size, attempt.board.capacity);
    final mouth = origin + layout.mouth();
    final center = origin + Offset(size.width / 2, size.height / 2);
    return center + _rotateDelta(mouth - center, angle);
  }

  _ActivePour? _pourFrom(int index) {
    for (final pour in _pours) {
      if (pour.from == index) return pour;
    }
    return null;
  }

  _ActivePour? _pourTo(int index) {
    for (final pour in _pours) {
      if (pour.to == index) return pour;
    }
    return null;
  }

  bool _waitingInvolves(int index) {
    return _waitingPours.any((pour) => pour.from == index || pour.to == index);
  }

  @override
  Widget build(BuildContext context) {
    _syncKeys();
    _syncLifts();
    final racks = attempt.board.racks;
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoRows = racks.length >= 7 || (racks.length >= 6 && constraints.maxWidth < 420);
        final split = twoRows ? (racks.length / 2).ceil() : racks.length;
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _onPointerDown,
          onPointerUp: _onPointerEnd,
          onPointerCancel: _onPointerEnd,
          child: Stack(
            key: _stackKey,
            clipBehavior: Clip.none,
            children: [
              Column(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        if (twoRows) Expanded(child: _row(0, split, 0.96, constraints.maxWidth)),
                        Expanded(
                          child: _row(twoRows ? split : 0, racks.length, 1, constraints.maxWidth),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              for (final pour in _pours) _pourOverlay(pour),
            ],
          ),
        );
      },
    );
  }

  Widget _pourOverlay(_ActivePour pour) {
    final fromRect = _rackRect(pour.from);
    final toRect = _rackRect(pour.to);
    if (fromRect == null || toRect == null) return const SizedBox.shrink();
    final frame = _frame(pour, fromRect, toRect);
    final toLayout = RackLayout(toRect.size, attempt.board.capacity);
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (frame.streamT > 0)
              CustomPaint(
                painter: PourStreamPainter(
                  from: _rotatedMouth(frame.origin, frame.size, frame.angle),
                  to: toRect.topLeft + toLayout.mouth(),
                  color: LanePalette.canopy(pour.color),
                  t: frame.streamT,
                ),
              ),
            Positioned(
              left: frame.origin.dx,
              top: frame.origin.dy,
              width: frame.size.width,
              height: frame.size.height,
              child: Transform.rotate(
                angle: frame.angle,
                child: _tubePaint(
                  index: pour.from,
                  drainCount: pour.count,
                  fillCount: 0,
                  drainT: frame.drainT,
                  fillT: 1,
                  fillColor: pour.color,
                  selected: false,
                  tilt: frame.angle,
                  wobble: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(int start, int end, double scale, double maxWidth) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = max(1, end - start);
        final width = (min(constraints.maxWidth, maxWidth) / count).clamp(46.0, 86.0);
        final aspect = attempt.board.capacity >= 4 ? 3.35 : 2.95;
        final rackH = min(constraints.maxHeight * scale, width * aspect + 18);
        return Align(
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = start; i < end; i++)
                SizedBox(
                  key: _rackKeys[i],
                  width: width,
                  height: rackH,
                  child: _RackTap(
                    index: i,
                    attempt: attempt,
                    colorMarks: widget.colorMarks,
                    shake: widget.shakeAll || widget.shakeRack == i ? widget.shakeT : 0,
                    hidden: _pourFrom(i) != null,
                    fillPour: _pourTo(i),
                    fillT: _fillTFor(i),
                    waitingFill: _waitingFill(i),
                    waitingDrain: _waitingDrain(i),
                    waitingColor: _waitingColor(i),
                    selectedEnabled: _pourFrom(i) == null,
                    lift: _liftT(i),
                    onTap: () => _handleRack(i),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  int _waitingFill(int index) {
    var count = 0;
    for (final pour in _waitingPours) {
      if (pour.to == index) count += pour.count;
    }
    return count;
  }

  int _waitingDrain(int index) {
    var count = 0;
    for (final pour in _waitingPours) {
      if (pour.from == index) count += pour.count;
    }
    return count;
  }

  CanopyColor? _waitingColor(int index) {
    for (final pour in _waitingPours) {
      if (pour.to == index || pour.from == index) return pour.color;
    }
    return null;
  }

  double _fillTFor(int index) {
    final pour = _pourTo(index);
    if (pour == null) return 1;
    final fromRect = _rackRect(pour.from);
    final toRect = _rackRect(pour.to);
    if (fromRect == null || toRect == null) return pour.controller.value;
    return _frame(pour, fromRect, toRect).fillT;
  }

  Widget _tubePaint({
    required int index,
    required int drainCount,
    required int fillCount,
    required double drainT,
    required double fillT,
    required CanopyColor? fillColor,
    required bool selected,
    required double tilt,
    required double wobble,
  }) {
    final rack = attempt.board.racks[index];
    var shown = rack.pieces.length;
    if (fillCount > 0) shown -= fillCount;
    if (_waitingInvolves(index)) {
      for (final pour in _waitingPours) {
        if (pour.to == index) shown -= pour.count;
        if (pour.from == index) shown += pour.count;
      }
    }
    shown = shown.clamp(0, rack.pieces.length + drainCount);
    final colors = <CanopyColor?>[
      for (var i = 0; i < min(shown, rack.pieces.length); i++) rack.pieces[i].color,
    ];
    final sleeved = <bool>[
      for (var i = 0; i < min(shown, rack.pieces.length); i++) attempt.board.isSleeved(rack.pieces[i]),
    ];
    if (drainCount > 0 && fillColor != null) {
      for (var i = 0; i < drainCount; i++) {
        colors.add(fillColor);
        sleeved.add(false);
      }
    }
    return CustomPaint(
      painter: RackPainter(
        capacity: attempt.board.capacity,
        colors: colors,
        sleeved: sleeved,
        complete: attempt.board.isRackComplete(index) && fillCount == 0 && drainCount == 0,
        locked: rack.locked,
        selected: selected,
        hintGlow: false,
        shake: 0,
        colorMarks: widget.colorMarks,
        drainCount: drainCount,
        drainT: drainT,
        fillCount: fillCount,
        fillT: fillT,
        fillColor: fillColor,
        tilt: tilt,
        surfaceWobble: wobble,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _ActivePour {
  _ActivePour({
    required this.id,
    required this.from,
    required this.to,
    required this.count,
    required this.color,
    required this.startLift,
    required this.controller,
  });

  final int id;
  final int from;
  final int to;
  final int count;
  final CanopyColor color;
  double startLift;
  final AnimationController controller;
}

class _PourFrame {
  const _PourFrame({
    required this.origin,
    required this.size,
    required this.angle,
    required this.drainT,
    required this.fillT,
    required this.streamT,
  });

  final Offset origin;
  final Size size;
  final double angle;
  final double drainT;
  final double fillT;
  final double streamT;
}

class _RackTap extends StatelessWidget {
  const _RackTap({
    required this.index,
    required this.attempt,
    required this.colorMarks,
    required this.shake,
    required this.hidden,
    required this.fillPour,
    required this.fillT,
    required this.waitingFill,
    required this.waitingDrain,
    required this.waitingColor,
    required this.selectedEnabled,
    required this.lift,
    required this.onTap,
  });

  final int index;
  final Attempt attempt;
  final bool colorMarks;
  final double shake;
  final bool hidden;
  final _ActivePour? fillPour;
  final double fillT;
  final int waitingFill;
  final int waitingDrain;
  final CanopyColor? waitingColor;
  final bool selectedEnabled;
  final double lift;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rack = attempt.board.racks[index];
    final fillCount = fillPour?.count ?? 0;
    var shown = rack.pieces.length - fillCount - waitingFill;
    shown = shown.clamp(0, rack.pieces.length);
    final colors = <CanopyColor?>[
      for (var i = 0; i < shown; i++) rack.pieces[i].color,
    ];
    final sleeved = <bool>[
      for (var i = 0; i < shown; i++) attempt.board.isSleeved(rack.pieces[i]),
    ];
    if (waitingDrain > 0 && waitingColor != null) {
      for (var i = 0; i < waitingDrain; i++) {
        colors.add(waitingColor);
        sleeved.add(false);
      }
    }
    final selected = selectedEnabled && attempt.heldFrom == index;
    final hintDest = attempt.hint?.to == index;
    final hintFrom = attempt.hint?.from == index;
    final wobble = fillPour == null ? 0.0 : sin(fillT * pi * 3) * 1.6 * (1 - fillT);

    return Semantics(
      button: true,
      label: 'Tube ${index + 1}',
      onTap: onTap,
      excludeSemantics: true,
      child: Opacity(
        opacity: hidden ? 0 : 1,
        child: Transform.translate(
          offset: Offset(0, -22 * lift),
          child: CustomPaint(
            painter: RackPainter(
              capacity: attempt.board.capacity,
              colors: colors,
              sleeved: sleeved,
              complete: attempt.board.isRackComplete(index) && fillCount == 0,
              locked: rack.locked,
              selected: selected,
              hintGlow: hintDest || hintFrom,
              shake: shake,
              colorMarks: colorMarks,
              drainCount: waitingDrain,
              drainT: 0,
              fillCount: fillCount,
              fillT: fillT,
              fillColor: fillPour?.color ?? waitingColor,
              surfaceWobble: wobble,
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: LanePalette.creamDim.withValues(alpha: 0.8),
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
