import 'canopy_color.dart';
import 'umbrella_piece.dart';

/// A street rack. Pieces are stored bottom to top.
class RackState {
  RackState({
    required this.pieces,
    this.locked = false,
    this.lockColor,
    this.isExtra = false,
  });

  final List<UmbrellaPiece> pieces;
  bool locked;
  final CanopyColor? lockColor;
  final bool isExtra;

  bool get isEmpty => pieces.isEmpty;
  bool get isNotEmpty => pieces.isNotEmpty;
  UmbrellaPiece? get top => pieces.isEmpty ? null : pieces.last;
  int get height => pieces.length;

  RackState copy() {
    return RackState(
      pieces: List<UmbrellaPiece>.from(pieces),
      locked: locked,
      lockColor: lockColor,
      isExtra: isExtra,
    );
  }

  bool isComplete(int capacity) {
    if (pieces.length != capacity || pieces.isEmpty) return false;
    final color = pieces.first.color;
    return pieces.every((piece) => piece.color == color);
  }

  bool isFull(int capacity) => pieces.length >= capacity;

  bool isMonochrome() {
    if (pieces.isEmpty) return true;
    final color = pieces.first.color;
    return pieces.every((piece) => piece.color == color);
  }
}
