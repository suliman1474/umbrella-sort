import 'package:material_ui/material_ui.dart';

import '../../theme/lane_palette.dart';

class LaneButton extends StatelessWidget {
  const LaneButton({
    super.key,
    required this.label,
    required this.onTap,
    this.primary = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onTap;
  final bool primary;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final child = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48, minWidth: 44),
      child: Material(
        color: primary ? const Color(0xFFE39A3C) : const Color(0xCC1A2228),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: primary ? const Color(0x00E39A3C) : const Color(0x33E8EEF4)),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: primary ? const Color(0xFF1A140C) : LanePalette.cream,
                  fontSize: primary ? 20 : 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: child) : child;
  }
}

class LanePill extends StatelessWidget {
  const LanePill({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    this.accent = false,
    this.badge,
  });

  final String label;
  final String semanticLabel;
  final VoidCallback? onTap;
  final bool accent;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: accent ? const Color(0xFFE39A3C) : const Color(0xFF1A2228),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: accent ? const Color(0x00E39A3C) : const Color(0x33E8EEF4),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: accent ? const Color(0xFF1A140C) : const Color(0xFFE8EEF4),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    badge!,
                    style: TextStyle(
                      color: accent ? const Color(0xFF1A140C) : const Color(0xFFB7C2CC),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LaneOrb extends StatelessWidget {
  const LaneOrb({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.caption,
    this.accent = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final String? badge;
  final String? caption;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final fill = accent ? const Color(0xE0E39A3C) : const Color(0xD91A2228);
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                customBorder: const CircleBorder(),
                child: Ink(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: fill,
                    border: Border.all(
                      color: accent ? const Color(0x00E39A3C) : const Color(0x33E8EEF4),
                      width: 1.4,
                    ),
                    boxShadow: const [
                      BoxShadow(color: Color(0x66000000), blurRadius: 12, offset: Offset(0, 4)),
                    ],
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Center(child: Icon(icon, color: LanePalette.cream, size: 24)),
                      if (badge != null)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE39A3C),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0x33E8EEF4)),
                            ),
                            child: Text(
                              badge!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: LanePalette.cream,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (caption != null) ...[
              const SizedBox(height: 4),
              Text(
                caption!,
                style: const TextStyle(color: LanePalette.creamDim, fontSize: 11),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
