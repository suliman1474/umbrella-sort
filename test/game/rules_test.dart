import 'package:flutter_test/flutter_test.dart';
import 'package:umbrella_sort/game/attempt.dart';
import 'package:umbrella_sort/game/board.dart';
import 'package:umbrella_sort/game/canopy_color.dart';
import 'package:umbrella_sort/game/level_def.dart';
import 'package:umbrella_sort/game/level_pack.dart';
import 'package:umbrella_sort/game/solver.dart';

void main() {
  test('lift only the top umbrella and drop on same color or empty', () {
    final level = LevelDef(
      id: 99,
      capacity: 3,
      racks: [
        [LevelSlot(CanopyColor.cherry), LevelSlot(CanopyColor.marigold)],
        [LevelSlot(CanopyColor.marigold)],
        [],
      ],
      solution: const [],
    );
    final board = Board.fromLevel(level);
    expect(board.canLift(0), isTrue);
    expect(board.checkDrop(0, 1).legal, isTrue);
    expect(board.checkDrop(0, 2).legal, isTrue);

    final other = Board.fromLevel(
      LevelDef(
        id: 98,
        capacity: 3,
        racks: [
          [LevelSlot(CanopyColor.cherry)],
          [LevelSlot(CanopyColor.marigold)],
          [],
        ],
        solution: const [],
      ),
    );
    expect(other.checkDrop(0, 1).legal, isFalse);
    expect(other.checkDrop(0, 1).message, 'Same color, or an empty tube.');
  });

  test('sleeved top refuses a drop until the paper is lifted', () {
    final board = Board.fromLevel(
      LevelDef(
        id: 97,
        capacity: 3,
        racks: [
          [LevelSlot(CanopyColor.cherry)],
          [LevelSlot(CanopyColor.cherry, sleeved: true)],
          [],
        ],
        solution: const [],
      ),
    );
    expect(board.isSleeved(board.racks[1].top!), isTrue);
    final check = board.checkDrop(0, 1);
    expect(check.legal, isFalse);
    expect(check.message, 'Lift that wrap first.');
    board.revealTop(1);
    expect(board.isRevealed(board.racks[1].top!), isTrue);
  });

  test('undo keeps a torn sleeve revealed', () {
    final attempt = Attempt.start(
      LevelDef(
        id: 96,
        capacity: 3,
        racks: [
          [LevelSlot(CanopyColor.cherry, sleeved: true), LevelSlot(CanopyColor.marigold)],
          [],
          [LevelSlot(CanopyColor.marigold), LevelSlot(CanopyColor.cherry), LevelSlot(CanopyColor.cherry)],
        ],
        solution: const [],
      ),
      adsRemoved: true,
    );
    expect(attempt.tapRack(0), 'lift');
    expect(attempt.tapRack(1), 'drop');
    final buried = attempt.board.racks[0].top!;
    expect(attempt.board.isRevealed(buried), isTrue);
    expect(attempt.undo(), 'undo');
    final restored = attempt.board.racks[0].pieces.first;
    expect(attempt.board.isRevealed(restored), isTrue);
  });

  test('chapter 1 has 20 solvable levels with stored solutions', () {
    expect(chapter1Levels, hasLength(20));
    for (final level in chapter1Levels) {
      expect(level.capacity, level.id <= 3 ? 3 : 4);
      expect(level.racks.any((rack) => rack.isEmpty), isTrue);
      expect(solutionWins(level), isTrue, reason: 'level ${level.id} solution');
      final solved = solveLevel(level, maxVisited: 400000);
      expect(solved.solved, isTrue, reason: 'level ${level.id} solver');
      expect(Board.fromLevel(level).isStuck(), isFalse);
    }
  });

  test('a matching top run pours together', () {
    final board = Board.fromLevel(
      LevelDef(
        id: 95,
        capacity: 4,
        racks: [
          [LevelSlot(CanopyColor.cherry), LevelSlot(CanopyColor.marigold), LevelSlot(CanopyColor.marigold)],
          [],
        ],
        solution: const [],
      ),
    );
    expect(board.pour(0, 1), 2);
    expect(board.racks[0].pieces, hasLength(1));
    expect(board.racks[1].pieces, hasLength(2));
  });

  test('an illegal pour puts the selected tube back down', () {
    final attempt = Attempt.start(
      LevelDef(
        id: 94,
        capacity: 3,
        racks: [
          [LevelSlot(CanopyColor.cherry)],
          [LevelSlot(CanopyColor.marigold)],
          [],
        ],
        solution: const [],
      ),
      adsRemoved: true,
    );
    expect(attempt.tapRack(0), 'lift');
    expect(attempt.heldFrom, 0);
    expect(attempt.tapRack(1), 'illegal');
    expect(attempt.heldFrom, isNull);
    expect(attempt.board.racks[0].pieces, hasLength(1));
    expect(attempt.board.racks[1].pieces, hasLength(1));
  });

  test('a hidden layer keeps a full same-color tube unfinished', () {
    final attempt = Attempt.start(
      LevelDef(
        id: 93,
        capacity: 3,
        racks: [
          [
            LevelSlot(CanopyColor.marigold, sleeved: true),
            LevelSlot(CanopyColor.marigold),
            LevelSlot(CanopyColor.marigold),
          ],
          [],
        ],
        solution: const [],
      ),
      adsRemoved: true,
    );
    expect(attempt.board.isRackComplete(0), isFalse);
    expect(attempt.board.isWon(), isFalse);
    expect(attempt.tapRack(0), 'lift');
    expect(attempt.heldFrom, 0);
    expect(attempt.tapRack(1), 'drop');
    expect(attempt.board.racks[0].pieces, hasLength(1));
    expect(attempt.board.isSleeved(attempt.board.racks[0].top!), isFalse);
    expect(attempt.board.isRackComplete(0), isFalse);
  });

  test('complete rack snaps closed to further moves', () {
    final board = Board.fromLevel(chapter1Levels.first);
    for (final move in chapter1Levels.first.solution) {
      board.pour(move.from, move.to);
    }
    expect(board.isWon(), isTrue);
    expect(board.canLift(0) || board.canLift(1) || board.canLift(2), isFalse);
  });
}
