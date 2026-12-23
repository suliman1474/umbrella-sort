import 'dart:collection';

import 'board.dart';
import 'level_def.dart';
import 'sort_move.dart';

class SolveResult {
  const SolveResult({required this.solved, required this.moves, required this.visited});

  final bool solved;
  final List<SortMove> moves;
  final int visited;
}

/// Breadth-first solver. Sleeves stay hidden until a lift would reveal them.
SolveResult solveBoard(Board start, {int maxVisited = 250000}) {
  if (start.isWon()) {
    return const SolveResult(solved: true, moves: [], visited: 1);
  }
  final queue = Queue<_Node>();
  final seen = <String>{};
  final origin = start.copy();
  queue.add(_Node(origin, const []));
  seen.add(origin.stateKey());
  var visited = 0;

  while (queue.isNotEmpty) {
    final node = queue.removeFirst();
    visited++;
    if (visited > maxVisited) {
      return SolveResult(solved: false, moves: const [], visited: visited);
    }
    for (final move in node.board.legalMoves()) {
      final next = node.board.copy();
      final piece = next.lift(move.from);
      next.drop(move.to, piece);
      final key = next.stateKey();
      if (!seen.add(key)) continue;
      final path = [...node.path, move];
      if (next.isWon()) {
        return SolveResult(solved: true, moves: path, visited: visited);
      }
      queue.add(_Node(next, path));
    }
  }
  return SolveResult(solved: false, moves: const [], visited: visited);
}

SolveResult solveLevel(LevelDef level, {int maxVisited = 250000}) {
  return solveBoard(Board.fromLevel(level), maxVisited: maxVisited);
}

/// Replay a stored solution and confirm it wins.
bool solutionWins(LevelDef level) {
  final board = Board.fromLevel(level);
  for (final move in level.solution) {
    if (!board.canLift(move.from)) return false;
    if (!board.checkDrop(move.from, move.to).legal) return false;
    final piece = board.lift(move.from);
    board.drop(move.to, piece);
  }
  return board.isWon();
}

class _Node {
  _Node(this.board, this.path);
  final Board board;
  final List<SortMove> path;
}
