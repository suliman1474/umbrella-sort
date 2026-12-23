import 'dart:math';

import 'package:umbrella_sort/game/board.dart';
import 'package:umbrella_sort/game/canopy_color.dart';
import 'package:umbrella_sort/game/level_def.dart';
import 'package:umbrella_sort/game/solver.dart';
import 'package:umbrella_sort/game/sort_move.dart';

/// Reverse-shuffles solved racks, then stores a BFS solution.
void main() {
  final specs = <_Spec>[
    _Spec(1, 3, 2, 1, 8, 0),
    _Spec(2, 3, 2, 1, 14, 0),
    _Spec(3, 3, 3, 1, 18, 0),
    _Spec(4, 4, 3, 1, 22, 0),
    _Spec(5, 4, 4, 2, 24, 0),
    _Spec(6, 4, 4, 2, 28, 0),
    _Spec(7, 4, 4, 1, 30, 0),
    _Spec(8, 4, 4, 2, 26, 1),
    _Spec(9, 4, 4, 2, 30, 2),
    _Spec(10, 4, 5, 2, 32, 3),
    _Spec(11, 4, 5, 2, 36, 4),
    _Spec(12, 4, 5, 2, 38, 5),
    _Spec(13, 4, 5, 1, 40, 5),
    _Spec(14, 4, 5, 1, 42, 6),
    _Spec(15, 4, 5, 1, 44, 7),
    _Spec(16, 4, 5, 1, 46, 8),
    _Spec(17, 4, 5, 1, 48, 8),
    _Spec(18, 4, 5, 1, 50, 9),
    _Spec(19, 4, 5, 1, 52, 10),
    _Spec(20, 4, 5, 1, 56, 10),
  ];

  final colors = [
    CanopyColor.cherry,
    CanopyColor.marigold,
    CanopyColor.leaf,
    CanopyColor.teal,
    CanopyColor.cobalt,
  ];

  print('// Generated chapter 1 pack.');
  for (final spec in specs) {
    final level = _build(spec, colors);
    stdoutLevel(level);
  }
}

class _Spec {
  _Spec(this.id, this.capacity, this.colorCount, this.empty, this.shuffles, this.sleeves);
  final int id;
  final int capacity;
  final int colorCount;
  final int empty;
  final int shuffles;
  final int sleeves;
}

LevelDef _build(_Spec spec, List<CanopyColor> palette) {
  final rng = Random(1000 + spec.id * 97);
  for (var attempt = 0; attempt < 80; attempt++) {
    final racks = <List<LevelSlot>>[];
    for (var c = 0; c < spec.colorCount; c++) {
      racks.add(List<LevelSlot>.filled(spec.capacity, LevelSlot(palette[c]), growable: true));
    }
    for (var e = 0; e < spec.empty; e++) {
      racks.add(<LevelSlot>[]);
    }
    _shuffle(racks, spec.capacity, spec.shuffles, rng);
    if (_alreadySolved(racks, spec.capacity)) continue;
    if (racks.every((rack) => rack.isEmpty)) continue;
    if (racks.where((rack) => rack.isEmpty).isEmpty) continue;
    _applySleeves(racks, spec.sleeves, rng);
    final draft = LevelDef(
      id: spec.id,
      capacity: spec.capacity,
      racks: racks,
      solution: const [],
    );
    final board = Board.fromLevel(draft);
    if (board.isStuck() || board.isWon()) continue;
    final solved = solveLevel(draft, maxVisited: 400000);
    if (!solved.solved || solved.moves.isEmpty) continue;
    if (solved.moves.length < 3 && spec.id > 1) continue;
    return LevelDef(
      id: spec.id,
      capacity: spec.capacity,
      racks: racks,
      solution: solved.moves,
    );
  }
  throw StateError('Could not generate level ${spec.id}');
}

void _shuffle(List<List<LevelSlot>> racks, int capacity, int steps, Random rng) {
  var applied = 0;
  var guard = 0;
  while (applied < steps && guard < steps * 40) {
    guard++;
    final from = rng.nextInt(racks.length);
    final to = rng.nextInt(racks.length);
    if (from == to) continue;
    if (racks[from].isEmpty) continue;
    if (racks[to].length >= capacity) continue;
    // Reverse of a legal single-umbrella drop:
    // taking the top of [from] onto [to] is legal in reverse only if
    // the forward drop from [to] onto [from] would have been legal.
    final moving = racks[from].last;
    final destAfter = racks[from].sublist(0, racks[from].length - 1);
    final destLegal = destAfter.isEmpty || destAfter.last.color == moving.color;
    if (!destLegal) continue;
    // Source in the previous state must not have been complete.
    final prevSource = [...racks[to], moving];
    if (prevSource.length == capacity &&
        prevSource.every((slot) => slot.color == moving.color)) {
      continue;
    }
    racks[from].removeLast();
    racks[to].add(moving);
    applied++;
  }
}

void _applySleeves(List<List<LevelSlot>> racks, int count, Random rng) {
  if (count <= 0) return;
  final buried = <List<int>>[];
  for (var r = 0; r < racks.length; r++) {
    for (var i = 0; i < racks[r].length; i++) {
      // Prefer buried umbrellas so the first sleeve is under a visible top.
      if (i < racks[r].length - 1) buried.add([r, i]);
    }
  }
  buried.shuffle(rng);
  var placed = 0;
  for (final pos in buried) {
    if (placed >= count) break;
    final rack = racks[pos[0]];
    final slot = rack[pos[1]];
    rack[pos[1]] = LevelSlot(slot.color, sleeved: true);
    placed++;
  }
}

bool _alreadySolved(List<List<LevelSlot>> racks, int capacity) {
  for (final rack in racks) {
    if (rack.isEmpty) continue;
    if (rack.length != capacity) return false;
    final color = rack.first.color;
    if (rack.any((slot) => slot.color != color)) return false;
  }
  return true;
}

void stdoutLevel(LevelDef level) {
  print('  LevelDef(');
  print('    id: ${level.id},');
  print('    capacity: ${level.capacity},');
  print('    racks: [');
  for (final rack in level.racks) {
    final slots = rack.map((slot) {
      final color = 'CanopyColor.${slot.color.name}';
      if (slot.sleeved) return 'LevelSlot($color, sleeved: true)';
      return 'LevelSlot($color)';
    }).join(', ');
    print('      [$slots],');
  }
  print('    ],');
  print('    solution: [');
  for (final SortMove move in level.solution) {
    print('      SortMove(${move.from}, ${move.to}),');
  }
  print('    ],');
  print('  ),');
}
