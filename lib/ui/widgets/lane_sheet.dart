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
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        decoration: BoxDecoration(
          color: LanePalette.sheet,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0x33E8EEF4)),
          boxShadow: const [
            BoxShadow(color: Color(0x88000000), blurRadius: 24, offset: Offset(0, 10)),
          ],
        ),
        child: child,
      ),
    );
  }
}
