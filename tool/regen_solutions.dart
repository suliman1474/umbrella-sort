import 'package:umbrella_sort/game/level_pack.dart';
import 'package:umbrella_sort/game/solver.dart';

void main() {
  for (final level in chapter1Levels) {
    final solved = solveLevel(level, maxVisited: 400000);
    if (!solved.solved) {
      throw StateError('level ${level.id} unsolved after ${solved.visited}');
    }
    final moves = solved.moves.map((move) => 'SortMove(${move.from}, ${move.to})').join(', ');
    print('LEVEL ${level.id} PAR ${solved.moves.length}');
    print(moves);
  }
}
