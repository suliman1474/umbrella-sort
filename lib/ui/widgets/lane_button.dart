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
        color: primary ? const Color(0xFF8A6232) : const Color(0xCC1A2230),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: LanePalette.gold.withValues(alpha: 0.7)),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: LanePalette.cream,
                  fontSize: primary ? 20 : 16,
                  fontWeight: FontWeight.w600,
                  shadows: const [Shadow(color: Colors.black54, blurRadius: 6)],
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

class LaneIconButton extends StatelessWidget {
  const LaneIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.label,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: LanePalette.cream),
              if (label != null)
                Text(label!, style: const TextStyle(color: LanePalette.creamDim, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
