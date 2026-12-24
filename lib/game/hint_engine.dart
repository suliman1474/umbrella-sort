import 'board.dart';
import 'level_def.dart';
import 'sort_move.dart';

class HintChoice {
  const HintChoice(this.move);
  final SortMove move;
}

/// Picks one legal move. Never reveals a sleeved color the rules have not shown.
HintChoice? chooseHint({
  required Board board,
  required LevelDef level,
  required List<SortMove> movesSoFar,
}) {
  final legal = board.legalMoves();
  if (legal.isEmpty) return null;

  if (_onSolutionPrefix(level.solution, movesSoFar) &&
      movesSoFar.length < level.solution.length) {
    final next = level.solution[movesSoFar.length];
    if (legal.contains(next) &&
        board.canLift(next.from) &&
        board.checkDrop(next.from, next.to).legal) {
      return HintChoice(next);
    }
  }

  final last = movesSoFar.isEmpty ? null : movesSoFar.last;
  final nonReverse = legal.where((move) {
    if (last == null) return true;
    return !(move.from == last.to && move.to == last.from);
  }).toList();

  final pool = nonReverse.isEmpty ? legal : nonReverse;
  pool.sort((a, b) {
    final aScore = _score(board, a);
    final bScore = _score(board, b);
    return bScore.compareTo(aScore);
  });
  return HintChoice(pool.first);
}

bool _onSolutionPrefix(List<SortMove> solution, List<SortMove> played) {
  if (played.length > solution.length) return false;
  for (var i = 0; i < played.length; i++) {
    if (played[i] != solution[i]) return false;
  }
  return true;
}

int _score(Board board, SortMove move) {
  final dest = board.racks[move.to];
  if (dest.isEmpty) return 1;
  return 3;
}
