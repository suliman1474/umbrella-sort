import 'dart:math';

import 'canopy_color.dart';
import 'level_def.dart';
import 'rack_state.dart';
import 'sort_move.dart';
import 'umbrella_piece.dart';

enum DropRefuse {
  none,
  full,
  complete,
  locked,
  differentColor,
  sleevedTop,
  sameRack,
}

class DropCheck {
  const DropCheck.ok() : legal = true, refuse = DropRefuse.none;
  const DropCheck.no(this.refuse) : legal = false;

  final bool legal;
  final DropRefuse refuse;

  String get message {
    switch (refuse) {
      case DropRefuse.sleevedTop:
        return 'Lift that wrap first.';
      case DropRefuse.none:
        return '';
      default:
        return 'Same color, or an empty tube.';
    }
  }
}

/// Mutable board used by play, hints, and the solver.
class Board {
  Board({
    required this.capacity,
    required this.racks,
    required this.revealedIds,
    required this.piecesById,
  });

  final int capacity;
  final List<RackState> racks;
  final Set<int> revealedIds;
  final Map<int, UmbrellaPiece> piecesById;

  factory Board.fromLevel(LevelDef level) {
    final piecesById = <int, UmbrellaPiece>{};
    final racks = <RackState>[];
    var nextId = 0;
    for (var r = 0; r < level.racks.length; r++) {
      final pieces = <UmbrellaPiece>[];
      for (final slot in level.racks[r]) {
        final piece = UmbrellaPiece(
          id: nextId++,
          color: slot.color,
          authoredSleeved: slot.sleeved,
        );
        piecesById[piece.id] = piece;
        pieces.add(piece);
      }
      LevelLock? lock;
      for (final candidate in level.locks) {
        if (candidate.rackIndex == r) {
          lock = candidate;
          break;
        }
      }
      racks.add(
        RackState(
          pieces: pieces,
          locked: lock != null,
          lockColor: lock?.keyColor,
        ),
      );
    }
    final board = Board(
      capacity: level.capacity,
      racks: racks,
      revealedIds: <int>{},
      piecesById: piecesById,
    );
    board.revealStartingTops();
    board.openLocksIfReady();
    return board;
  }

  Board copy() {
    return Board(
      capacity: capacity,
      racks: racks.map((rack) => rack.copy()).toList(),
      revealedIds: Set<int>.from(revealedIds),
      piecesById: piecesById,
    );
  }

  int get rackCount => racks.length;

  Set<CanopyColor> get colors {
    return piecesById.values.map((piece) => piece.color).toSet();
  }

  bool isRevealed(UmbrellaPiece piece) {
    return !piece.authoredSleeved || revealedIds.contains(piece.id);
  }

  bool isSleeved(UmbrellaPiece piece) => !isRevealed(piece);

  void reveal(UmbrellaPiece piece) {
    revealedIds.add(piece.id);
  }

  /// Tops that start uncovered are readable even if authored sleeved.
  void revealStartingTops() {
    for (final rack in racks) {
      final top = rack.top;
      if (top != null && top.authoredSleeved) {
        // Spec: a sleeved top can be lifted; color stays hidden until lift.
        // Do not auto-reveal a sleeved top at start.
      }
      // Buried sleeved pieces stay hidden until the umbrella above is lifted.
    }
    // Also open any lock whose key is already complete.
    openLocksIfReady();
  }

  bool isRackComplete(int rackIndex) {
    if (rackIndex < 0 || rackIndex >= racks.length) return false;
    final rack = racks[rackIndex];
    if (!rack.isComplete(capacity)) return false;
    return rack.pieces.every((piece) => !isSleeved(piece));
  }

  bool canLift(int rackIndex) {
    if (rackIndex < 0 || rackIndex >= racks.length) return false;
    final rack = racks[rackIndex];
    if (rack.locked || rack.isEmpty) return false;
    if (isRackComplete(rackIndex)) return false;
    return true;
  }

  DropCheck checkDrop(int from, int to, {UmbrellaPiece? held}) {
    if (from == to) {
      return const DropCheck.no(DropRefuse.sameRack);
    }
    if (to < 0 || to >= racks.length) {
      return const DropCheck.no(DropRefuse.locked);
    }
    final dest = racks[to];
    final piece = held ?? racks[from].top;
    if (piece == null) {
      return const DropCheck.no(DropRefuse.differentColor);
    }
    if (dest.locked) return const DropCheck.no(DropRefuse.locked);
    if (isRackComplete(to)) return const DropCheck.no(DropRefuse.complete);
    if (dest.isFull(capacity)) return const DropCheck.no(DropRefuse.full);
    if (dest.isEmpty) return const DropCheck.ok();
    final top = dest.top!;
    if (isSleeved(top)) return const DropCheck.no(DropRefuse.sleevedTop);
    if (top.color != piece.color) {
      return const DropCheck.no(DropRefuse.differentColor);
    }
    return const DropCheck.ok();
  }

  List<int> legalDestinations(int from, {UmbrellaPiece? held}) {
    final dests = <int>[];
    for (var i = 0; i < racks.length; i++) {
      if (checkDrop(from, i, held: held).legal) dests.add(i);
    }
    return dests;
  }

  List<SortMove> legalMoves() {
    final moves = <SortMove>[];
    for (var from = 0; from < racks.length; from++) {
      if (!canLift(from)) continue;
      for (final to in legalDestinations(from)) {
        moves.add(SortMove(from, to));
      }
    }
    return moves;
  }

  /// Lift reveals a sleeved top. Returns the piece now held; board top is removed.
  UmbrellaPiece lift(int rackIndex) {
    if (!canLift(rackIndex)) {
      throw StateError('Cannot lift from rack $rackIndex');
    }
    final rack = racks[rackIndex];
    final piece = rack.pieces.removeLast();
    if (piece.authoredSleeved) {
      reveal(piece);
    }
    final exposed = rack.top;
    if (exposed != null && exposed.authoredSleeved) {
      reveal(exposed);
    }
    return piece;
  }

  void drop(int rackIndex, UmbrellaPiece piece) {
    racks[rackIndex].pieces.add(piece);
    openLocksIfReady();
  }

  void revealTop(int rackIndex) {
    final top = racks[rackIndex].top;
    if (top != null && top.authoredSleeved) {
      reveal(top);
    }
  }

  /// Consecutive revealed layers of the top color. A hidden top counts as one.
  int topRun(int rackIndex) {
    final rack = racks[rackIndex];
    if (rack.isEmpty) return 0;
    final top = rack.top!;
    if (isSleeved(top)) return 1;
    var count = 0;
    for (var i = rack.pieces.length - 1; i >= 0; i--) {
      final piece = rack.pieces[i];
      if (isSleeved(piece) || piece.color != top.color) break;
      count++;
    }
    return count;
  }

  int pourAmount(int from, int to) {
    if (!checkDrop(from, to).legal) return 0;
    final space = capacity - racks[to].pieces.length;
    return min(topRun(from), space);
  }

  /// Pour the top matching run, up to the free space in the destination.
  int pour(int from, int to) {
    revealTop(from);
    final count = pourAmount(from, to);
    if (count <= 0) {
      throw StateError('Cannot pour from $from to $to');
    }
    for (var i = 0; i < count; i++) {
      drop(to, lift(from));
    }
    return count;
  }

  void returnHeld(int rackIndex, UmbrellaPiece piece) {
    racks[rackIndex].pieces.add(piece);
  }

  bool isWon() {
    if (racks.any((rack) => rack.locked)) return false;
    for (final rack in racks) {
      if (rack.isEmpty) continue;
      if (!rack.isComplete(capacity)) return false;
      if (rack.pieces.any(isSleeved)) return false;
    }
    final complete = [
      for (var i = 0; i < racks.length; i++)
        if (isRackComplete(i)) i,
    ].length;
    return complete == colors.length;
  }

  bool isStuck() {
    if (isWon()) return false;
    return legalMoves().isEmpty;
  }

  bool hasCompleteColor(CanopyColor color) {
    return racks.any(
      (rack) =>
          rack.isComplete(capacity) &&
          rack.pieces.every((piece) => !isSleeved(piece)) &&
          rack.pieces.first.color == color,
    );
  }

  void openLocksIfReady() {
    for (final rack in racks) {
      if (!rack.locked) continue;
      final key = rack.lockColor;
      if (key != null && hasCompleteColor(key)) {
        rack.locked = false;
      }
    }
  }

  void addExtraRack() {
    racks.add(RackState(pieces: <UmbrellaPiece>[], isExtra: true));
  }

  bool get hasExtraRack => racks.any((rack) => rack.isExtra);

  /// Canonical key for solver visited-set. Revealed state matters for sleeved tops.
  String stateKey() {
    final buffer = StringBuffer();
    for (final rack in racks) {
      buffer.write(rack.locked ? 'L' : 'U');
      buffer.write(rack.isExtra ? 'X' : 'N');
      for (final piece in rack.pieces) {
        buffer
          ..write(piece.color.token)
          ..write(isSleeved(piece) ? 's' : 'v');
      }
      buffer.write('|');
    }
    return buffer.toString();
  }

  Map<String, Object?> toJson() {
    return {
      'capacity': capacity,
      'revealed': revealedIds.toList(),
      'pieces': piecesById.values.map((piece) => piece.toJson()).toList(),
      'racks': racks
          .map(
            (rack) => {
              'ids': rack.pieces.map((piece) => piece.id).toList(),
              'locked': rack.locked,
              'lockColor': rack.lockColor?.name,
              'extra': rack.isExtra,
            },
          )
          .toList(),
    };
  }

  factory Board.fromJson(Map<String, Object?> json) {
    final piecesJson = (json['pieces']! as List).cast<Map>();
    final piecesById = <int, UmbrellaPiece>{};
    for (final raw in piecesJson) {
      final piece = UmbrellaPiece.fromJson(Map<String, Object?>.from(raw));
      piecesById[piece.id] = piece;
    }
    final racksJson = (json['racks']! as List).cast<Map>();
    final racks = <RackState>[];
    for (final raw in racksJson) {
      final map = Map<String, Object?>.from(raw);
      final ids = (map['ids']! as List).cast<int>();
      final lockName = map['lockColor'] as String?;
      racks.add(
        RackState(
          pieces: ids.map((id) => piecesById[id]!).toList(),
          locked: map['locked']! as bool,
          lockColor: lockName == null ? null : CanopyColor.values.byName(lockName),
          isExtra: map['extra']! as bool,
        ),
      );
    }
    return Board(
      capacity: json['capacity']! as int,
      racks: racks,
      revealedIds: {...(json['revealed']! as List).cast<int>()},
      piecesById: piecesById,
    );
  }
}
