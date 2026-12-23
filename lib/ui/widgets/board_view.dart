import 'package:material_ui/material_ui.dart';

import '../../game/attempt.dart';
import '../../paint/rack_painter.dart';
import '../../theme/lane_palette.dart';

class BoardView extends StatelessWidget {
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
  });

  final Attempt attempt;
  final bool colorMarks;
  final bool reduceMotion;
  final double openT;
  final int? shakeRack;
  final double shakeT;
  final ValueChanged<int> onRackTap;
  final VoidCallback onPavementTap;

  @override
  Widget build(BuildContext context) {
    final racks = attempt.board.racks;
    final twoRows = racks.length >= 9;
    final split = twoRows ? (racks.length / 2).ceil() : racks.length;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPavementTap,
      child: Column(
        children: [
          if (attempt.held != null)
            SizedBox(
              height: 92,
              child: CustomPaint(
                painter: HeldUmbrellaPainter(
                  color: attempt.held!.color,
                  lift: 1,
                  colorMarks: colorMarks,
                ),
                child: const SizedBox.expand(),
              ),
            )
          else
            const SizedBox(height: 24),
          Expanded(
            child: Column(
              children: [
                if (twoRows) Expanded(child: _row(0, split, 0.86)),
                Expanded(child: _row(twoRows ? split : 0, racks.length, 1)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(int start, int end, double scale) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = end - start;
        final width = (constraints.maxWidth / count).clamp(48.0, 92.0);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = start; i < end; i++)
              SizedBox(
                width: width,
                height: constraints.maxHeight * scale,
                child: _RackTap(
                  index: i,
                  attempt: attempt,
                  colorMarks: colorMarks,
                  openT: openT,
                  shake: shakeRack == i ? shakeT : 0,
                  onTap: () => onRackTap(i),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _RackTap extends StatelessWidget {
  const _RackTap({
    required this.index,
    required this.attempt,
    required this.colorMarks,
    required this.openT,
    required this.shake,
    required this.onTap,
  });

  final int index;
  final Attempt attempt;
  final bool colorMarks;
  final double openT;
  final double shake;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rack = attempt.board.racks[index];
    final heldFromHere = attempt.heldFrom == index;
    final colors = [
      for (final piece in rack.pieces)
        attempt.board.isRevealed(piece) || !piece.authoredSleeved ? piece.color : piece.color,
    ];
    // Sleeved pieces still carry their true color into the painter, which draws paper instead.
    final sleeved = [
      for (final piece in rack.pieces) attempt.board.isSleeved(piece),
    ];
    final legal = attempt.held != null &&
        attempt.heldFrom != index &&
        attempt.board.checkDrop(attempt.heldFrom!, index, held: attempt.held).legal;
    final hintDest = attempt.hint?.to == index;
    final hintFrom = attempt.hint?.from == index;
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: RackPainter(
          capacity: attempt.board.capacity,
          colors: colors,
          sleeved: sleeved,
          complete: rack.isComplete(attempt.board.capacity),
          locked: rack.locked,
          emptyGlow: rack.isEmpty && (legal || attempt.held == null),
          hintGlow: legal || hintDest || hintFrom,
          shake: shake,
          openT: rack.isComplete(attempt.board.capacity) ? openT : 0,
          colorMarks: colorMarks,
          heldHiddenTop: heldFromHere,
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              '${index + 1}',
              style: TextStyle(
                color: LanePalette.creamDim.withValues(alpha: 0.0),
                fontSize: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
