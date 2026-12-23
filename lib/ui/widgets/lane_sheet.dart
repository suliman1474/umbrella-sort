import 'package:material_ui/material_ui.dart';

import '../../theme/lane_palette.dart';

class LaneSheet extends StatelessWidget {
  const LaneSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        decoration: BoxDecoration(
          color: LanePalette.sheet,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: LanePalette.gold.withValues(alpha: 0.45)),
        ),
        child: child,
      ),
    );
  }
}
