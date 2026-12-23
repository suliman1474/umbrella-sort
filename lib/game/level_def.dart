import 'canopy_color.dart';
import 'sort_move.dart';

class LevelSlot {
  const LevelSlot(this.color, {this.sleeved = false});

  final CanopyColor color;
  final bool sleeved;
}

class LevelLock {
  const LevelLock({required this.rackIndex, required this.keyColor});

  final int rackIndex;
  final CanopyColor keyColor;
}

/// Authored campaign level. Racks list pieces bottom to top.
class LevelDef {
  const LevelDef({
    required this.id,
    required this.capacity,
    required this.racks,
    required this.solution,
    this.locks = const [],
    this.chapter = 1,
  });

  final int id;
  final int capacity;
  final List<List<LevelSlot>> racks;
  final List<SortMove> solution;
  final List<LevelLock> locks;
  final int chapter;

  int get colorCount {
    final colors = <CanopyColor>{};
    for (final rack in racks) {
      for (final slot in rack) {
        colors.add(slot.color);
      }
    }
    return colors.length;
  }

  int get par => solution.length;
}
