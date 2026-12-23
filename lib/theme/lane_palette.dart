import 'package:material_ui/material_ui.dart';

import '../game/canopy_color.dart';

class LanePalette {
  static const night = Color(0xFF0B1220);
  static const dusk = Color(0xFF1A2740);
  static const wetStone = Color(0xFF1C2430);
  static const cobble = Color(0xFF2A3344);
  static const iron = Color(0xFF2C3038);
  static const ironLight = Color(0xFF5A616C);
  static const wood = Color(0xFF3A2A22);
  static const gold = Color(0xFFD4B483);
  static const cream = Color(0xFFF4E8D4);
  static const creamDim = Color(0xFFD9CBB4);
  static const window = Color(0xFFE0A24A);
  static const paper = Color(0xFFE8DCC4);
  static const paperEdge = Color(0xFFCDB892);
  static const sheet = Color(0xE6121824);
  static const danger = Color(0xFFC45A4A);

  static Color canopy(CanopyColor color) {
    switch (color) {
      case CanopyColor.cherry:
        return const Color(0xFFB4232C);
      case CanopyColor.marigold:
        return const Color(0xFFE0A12A);
      case CanopyColor.leaf:
        return const Color(0xFF3F8F4A);
      case CanopyColor.teal:
        return const Color(0xFF2A9A96);
      case CanopyColor.cobalt:
        return const Color(0xFF2B5CB8);
      case CanopyColor.violet:
        return const Color(0xFF6B4AA8);
      case CanopyColor.cream:
        return const Color(0xFFE8D7B0);
      case CanopyColor.ink:
        return const Color(0xFF2A2C32);
    }
  }

  static Color wrap(CanopyColor color) {
    switch (color) {
      case CanopyColor.cherry:
        return const Color(0xFF7A1820);
      case CanopyColor.marigold:
        return const Color(0xFFB07A16);
      case CanopyColor.leaf:
        return const Color(0xFF245C30);
      case CanopyColor.teal:
        return const Color(0xFF1A6866);
      case CanopyColor.cobalt:
        return const Color(0xFF1A3A78);
      case CanopyColor.violet:
        return const Color(0xFF4A2E78);
      case CanopyColor.cream:
        return const Color(0xFFB89A68);
      case CanopyColor.ink:
        return const Color(0xFF111216);
    }
  }
}
