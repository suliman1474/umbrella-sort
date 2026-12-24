/// The eight canopy colors from the design spec.
enum CanopyColor {
  cherry,
  marigold,
  leaf,
  teal,
  cobalt,
  violet,
  cream,
  ink;

  String get label {
    switch (this) {
      case CanopyColor.cherry:
        return 'cherry';
      case CanopyColor.marigold:
        return 'marigold';
      case CanopyColor.leaf:
        return 'leaf';
      case CanopyColor.teal:
        return 'teal';
      case CanopyColor.cobalt:
        return 'cobalt';
      case CanopyColor.violet:
        return 'violet';
      case CanopyColor.cream:
        return 'cream';
      case CanopyColor.ink:
        return 'ink';
    }
  }

  /// Short authoring token used in tests and debug dumps.
  String get token {
    switch (this) {
      case CanopyColor.cherry:
        return 'C';
      case CanopyColor.marigold:
        return 'M';
      case CanopyColor.leaf:
        return 'L';
      case CanopyColor.teal:
        return 'T';
      case CanopyColor.cobalt:
        return 'B';
      case CanopyColor.violet:
        return 'V';
      case CanopyColor.cream:
        return 'R';
      case CanopyColor.ink:
        return 'I';
    }
  }

  static CanopyColor fromToken(String token) {
    switch (token) {
      case 'C':
        return CanopyColor.cherry;
      case 'M':
        return CanopyColor.marigold;
      case 'L':
        return CanopyColor.leaf;
      case 'T':
        return CanopyColor.teal;
      case 'B':
        return CanopyColor.cobalt;
      case 'V':
        return CanopyColor.violet;
      case 'R':
        return CanopyColor.cream;
      case 'I':
        return CanopyColor.ink;
      default:
        throw FormatException('Unknown color token: $token');
    }
  }
}
