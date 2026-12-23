import 'package:material_ui/material_ui.dart';

import '../../game/level_pack.dart';
import '../../paint/rack_painter.dart';
import '../../paint/street_painter.dart';
import '../../state/app_controller.dart';
import '../../theme/lane_palette.dart';
import '../../game/canopy_color.dart';
import '../widgets/lane_button.dart';
import '../widgets/lane_sheet.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key, required this.app});

  final AppController app;

  @override
  Widget build(BuildContext context) {
    final current = app.save.lowestUnwonUnlocked.clamp(1, shippedLevelCount);
    return RainLayer(
      reduceMotion: app.save.reduceMotion,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => app.go(AppScreen.home),
                    icon: const Icon(Icons.arrow_back, color: LanePalette.cream),
                  ),
                  const Expanded(
                    child: Column(
                      children: [
                        Text('Parasol Lane', style: TextStyle(color: LanePalette.cream, fontSize: 22)),
                        Text(chapter1Name, style: TextStyle(color: LanePalette.creamDim, fontSize: 13)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.62,
                ),
                itemCount: chapter1Levels.length,
                itemBuilder: (context, index) {
                  final level = chapter1Levels[index];
                  final unlocked = level.id <= app.save.highestUnlocked;
                  final won = app.save.isWon(level.id);
                  final best = app.save.levels[level.id]?.bestMoves;
                  return GestureDetector(
                    onTap: () {
                      if (!unlocked) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Finish level ${level.id - 1} first.')),
                        );
                        return;
                      }
                      app.openLevel(level.id, replay: won);
                    },
                    child: Column(
                      children: [
                        Expanded(
                          child: Opacity(
                            opacity: unlocked ? 1 : 0.35,
                            child: CustomPaint(
                              painter: RackPainter(
                                capacity: 3,
                                colors: won
                                    ? [level.racks.expand((r) => r).first.color]
                                    : unlocked
                                        ? [CanopyColor.ink]
                                        : [CanopyColor.ink],
                                sleeved: const [false],
                                complete: won,
                                locked: !unlocked,
                                emptyGlow: false,
                                hintGlow: level.id == current,
                                shake: 0,
                                openT: won ? 1 : 0,
                                colorMarks: false,
                                heldHiddenTop: false,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          '${level.id}',
                          style: TextStyle(
                            color: unlocked ? LanePalette.cream : LanePalette.creamDim,
                            fontWeight: level.id == current ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        if (won && best != null)
                          Text('$best', style: const TextStyle(color: LanePalette.gold, fontSize: 11)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                children: [
                  Text('Level $current', style: const TextStyle(color: LanePalette.creamDim)),
                  const SizedBox(height: 8),
                  LaneButton(
                    label: 'Play',
                    primary: true,
                    onTap: () => app.openLevel(current, replay: app.save.isWon(current)),
                  ),
                ],
              ),
            ),
            if (app.pendingLevelId != null)
              LaneSheet(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Leave the stand you were sorting?',
                      style: TextStyle(color: LanePalette.cream, fontSize: 18),
                    ),
                    const SizedBox(height: 12),
                    LaneButton(label: 'Leave', primary: true, onTap: app.confirmLeaveAttempt),
                    const SizedBox(height: 8),
                    LaneButton(label: 'Stay', onTap: app.stayOnAttempt),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
