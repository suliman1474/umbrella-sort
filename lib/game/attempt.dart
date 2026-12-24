import 'board.dart';
import 'hint_engine.dart';
import 'level_def.dart';
import 'sort_move.dart';
import 'umbrella_piece.dart';

class EconomyBudget {
  const EconomyBudget({
    required this.freeUndos,
    required this.freeHints,
    required this.maxUndos,
    required this.maxHints,
  });

  final int freeUndos;
  final int freeHints;
  final int maxUndos;
  final int maxHints;

  static EconomyBudget forPlayer({required bool adsRemoved}) {
    if (adsRemoved) {
      return const EconomyBudget(
        freeUndos: 10,
        freeHints: 3,
        maxUndos: 10,
        maxHints: 3,
      );
    }
    return const EconomyBudget(
      freeUndos: 5,
      freeHints: 1,
      maxUndos: 10,
      maxHints: 3,
    );
  }
}

class HistoryFrame {
  HistoryFrame({
    required this.boardJson,
    required this.moveCount,
    required this.lastMove,
  });

  final Map<String, Object?> boardJson;
  final int moveCount;
  final SortMove? lastMove;
}

/// One in-progress attempt. Puzzle rules live here, separate from widgets.
class Attempt {
  Attempt({
    required this.level,
    required this.board,
    required this.budget,
    this.mode = AttemptMode.campaign,
    List<SortMove>? moves,
    int? undosLeft,
    int? hintsLeft,
    this.moveCount = 0,
    Set<int>? coachesShown,
  })  : moves = moves ?? <SortMove>[],
        undosLeft = undosLeft ?? budget.freeUndos,
        hintsLeft = hintsLeft ?? budget.freeHints,
        coachesShown = coachesShown ?? <int>{};

  final LevelDef level;
  final AttemptMode mode;
  Board board;
  EconomyBudget budget;
  final List<SortMove> moves;
  int moveCount;
  int undosLeft;
  int hintsLeft;
  int extraUndosGranted = 0;
  int extraHintsGranted = 0;
  bool extraRackUsed = false;
  final List<HistoryFrame> history = [];
  UmbrellaPiece? held;
  int? heldFrom;
  int lastPourCount = 0;
  SortMove? hint;
  final Set<int> coachesShown;
  String hintBar = 'Tap a tube, then tap the destination.';
  bool won = false;
  bool stuck = false;

  factory Attempt.start(LevelDef level, {required bool adsRemoved}) {
    final budget = EconomyBudget.forPlayer(adsRemoved: adsRemoved);
    return Attempt(
      level: level,
      board: Board.fromLevel(level),
      budget: budget,
    );
  }

  int get undosCap => budget.maxUndos;
  int get hintsCap => budget.maxHints;

  bool get canEarnUndo => undosLeft <= 0 && (budget.freeUndos + extraUndosGranted) < budget.maxUndos;
  bool get canEarnHint => hintsLeft <= 0 && (budget.freeHints + extraHintsGranted) < budget.maxHints;
  bool get canEarnExtraRack => !extraRackUsed && board.rackCount < 10;

  void grantUndo() {
    if ((budget.freeUndos + extraUndosGranted) >= budget.maxUndos) return;
    extraUndosGranted++;
    undosLeft++;
  }

  void grantHintCharge() {
    if ((budget.freeHints + extraHintsGranted) >= budget.maxHints) return;
    extraHintsGranted++;
    hintsLeft++;
  }

  bool addExtraRack() {
    if (!canEarnExtraRack) return false;
    board.addExtraRack();
    extraRackUsed = true;
    _refreshEndState();
    return true;
  }

  /// Tap a rack. Returns a short event name for UI/audio.
  String tapRack(int index) {
    hint = null;
    lastPourCount = 0;
    if (heldFrom != null) {
      if (index == heldFrom) {
        _cancelHold();
        hintBar = 'Tap a tube, then tap the destination.';
        return 'cancel';
      }
      final check = board.checkDrop(heldFrom!, index);
      if (!check.legal) {
        _cancelHold();
        hintBar = check.message;
        return 'illegal';
      }
      history.add(
        HistoryFrame(
          boardJson: board.toJson(),
          moveCount: moveCount,
          lastMove: moves.isEmpty ? null : moves.last,
        ),
      );
      lastPourCount = board.pour(heldFrom!, index);
      moves.add(SortMove(heldFrom!, index));
      moveCount++;
      held = null;
      heldFrom = null;
      hintBar = 'Tap a tube, then tap the destination.';
      _refreshEndState();
      if (won) return 'win';
      if (stuck) return 'stuck';
      if (board.isRackComplete(index)) return 'complete';
      return 'drop';
    }

    final rack = board.racks[index];
    if (rack.locked) {
      hintBar = 'Opens when the ${rack.lockColor?.label ?? ''} liquid is finished.';
      return 'locked';
    }
    if (board.isRackComplete(index)) {
      hintBar = 'This tube is finished.';
      return 'finished';
    }
    if (rack.isEmpty) {
      hintBar = 'Tap a tube, then tap the destination.';
      return 'empty';
    }
    board.revealTop(index);
    heldFrom = index;
    hintBar = 'Tube ${index + 1} selected. Tap the destination.';
    return 'lift';
  }

  String tapPavement() {
    hint = null;
    if (heldFrom == null) return 'none';
    _cancelHold();
    return 'cancel';
  }

  String undo() {
    hint = null;
    if (heldFrom != null) {
      _cancelHold();
    }
    if (history.isEmpty) {
      hintBar = 'Nothing to undo.';
      return 'empty';
    }
    if (undosLeft <= 0) {
      hintBar = 'No undos left. Restart is free.';
      return 'no-undos';
    }
    final revealed = Set<int>.from(board.revealedIds);
    final frame = history.removeLast();
    board = Board.fromJson(frame.boardJson);
    board.revealedIds
      ..clear()
      ..addAll(revealed);
    if (extraRackUsed && !board.hasExtraRack && board.rackCount < 10) {
      board.addExtraRack();
    }
    // Keep extra rack if it was added after the snapshot? Extra rack is attempt-level.
    moveCount = frame.moveCount;
    if (moves.isNotEmpty) moves.removeLast();
    undosLeft--;
    won = false;
    stuck = false;
    hintBar = 'Tap a tube, then tap the destination.';
    _refreshEndState();
    return 'undo';
  }

  HintChoice? requestHint() {
    if (hintsLeft <= 0) return null;
    if (heldFrom != null) _cancelHold();
    final choice = chooseHint(board: board, level: level, movesSoFar: moves);
    if (choice == null) {
      hintBar = 'Try pouring from a different tube, or restart.';
      return null;
    }
    hintsLeft--;
    hint = choice.move;
    hintBar = 'Pour from the lit tube into the other lit tube.';
    return choice;
  }

  void restart({required bool adsRemoved}) {
    final fresh = Attempt.start(level, adsRemoved: adsRemoved);
    board = fresh.board;
    budget = fresh.budget;
    moves.clear();
    history.clear();
    moveCount = 0;
    undosLeft = budget.freeUndos;
    hintsLeft = budget.freeHints;
    extraUndosGranted = 0;
    extraHintsGranted = 0;
    extraRackUsed = false;
    held = null;
    heldFrom = null;
    hint = null;
    won = false;
    stuck = false;
    hintBar = 'Tap a tube, then tap the destination.';
  }

  Map<String, Object?> toJson() {
    // Saving must not put a lifted umbrella back; snapshot the board as if it were returned.
    final boardJson = board.toJson();
    return {
      'mode': mode.name,
      'levelId': level.id,
      'board': boardJson,
      'moves': moves.map((move) => move.toJson()).toList(),
      'history': history
          .map(
            (frame) => {
              'board': frame.boardJson,
              'moveCount': frame.moveCount,
              'lastMove': frame.lastMove?.toJson(),
            },
          )
          .toList(),
      'moveCount': moveCount,
      'undosLeft': undosLeft,
      'hintsLeft': hintsLeft,
      'extraUndosGranted': extraUndosGranted,
      'extraHintsGranted': extraHintsGranted,
      'extraRackUsed': extraRackUsed,
      'coachesShown': coachesShown.toList(),
    };
  }

  static Attempt? fromJson(
    Map<String, Object?> json,
    LevelDef level, {
    required bool adsRemoved,
  }) {
    try {
      final budget = EconomyBudget.forPlayer(adsRemoved: adsRemoved);
      final attempt = Attempt(
        level: level,
        board: Board.fromJson(Map<String, Object?>.from(json['board']! as Map)),
        budget: budget,
        moves: (json['moves']! as List)
            .map((raw) => SortMove.fromJson(List<dynamic>.from(raw as List)))
            .toList(),
        undosLeft: json['undosLeft']! as int,
        hintsLeft: json['hintsLeft']! as int,
        moveCount: json['moveCount']! as int,
        coachesShown: {...(json['coachesShown'] as List? ?? const []).cast<int>()},
      );
      attempt.extraUndosGranted = json['extraUndosGranted'] as int? ?? 0;
      attempt.extraHintsGranted = json['extraHintsGranted'] as int? ?? 0;
      attempt.extraRackUsed = json['extraRackUsed'] as bool? ?? false;
      final historyJson = json['history'] as List? ?? const [];
      for (final raw in historyJson) {
        final map = Map<String, Object?>.from(raw as Map);
        final last = map['lastMove'] as List?;
        attempt.history.add(
          HistoryFrame(
            boardJson: Map<String, Object?>.from(map['board']! as Map),
            moveCount: map['moveCount']! as int,
            lastMove: last == null ? null : SortMove.fromJson(List<dynamic>.from(last)),
          ),
        );
      }
      attempt._refreshEndState();
      return attempt;
    } catch (_) {
      return null;
    }
  }

  void _cancelHold() {
    held = null;
    heldFrom = null;
  }

  void _refreshEndState() {
    won = board.isWon();
    stuck = !won && board.isStuck();
    if (stuck) {
      hintBar = 'Undo or restart.';
    }
  }
}

enum AttemptMode { campaign, daily }
