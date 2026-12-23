import 'package:material_ui/material_ui.dart';

import '../../paint/street_painter.dart';
import '../../state/app_controller.dart';
import '../../theme/lane_palette.dart';
import '../widgets/lane_button.dart';
import '../widgets/lane_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.app});

  final AppController app;

  @override
  Widget build(BuildContext context) {
    return RainLayer(
      reduceMotion: app.save.reduceMotion,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            children: [
              Row(
                children: [
                  LaneButton(
                    label: 'Settings',
                    expand: false,
                    onTap: () => app.openSettings(from: AppScreen.home),
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      LaneButton(
                        label: 'Shop',
                        expand: false,
                        onTap: () => app.openShop(from: AppScreen.home),
                      ),
                      if (app.save.adsRemoved)
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text('Ads off', style: TextStyle(color: LanePalette.gold, fontSize: 12)),
                        ),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              const Text(
                'Umbrella Sort',
                style: TextStyle(
                  color: LanePalette.cream,
                  fontSize: 34,
                  fontWeight: FontWeight.w600,
                  shadows: [Shadow(color: Colors.black87, blurRadius: 10)],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                app.homeStatus,
                style: const TextStyle(color: LanePalette.creamDim, fontSize: 16),
              ),
              if (app.save.lastSaveFailed)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Last visit may not have been kept.',
                    style: TextStyle(color: LanePalette.gold, fontSize: 13),
                  ),
                ),
              const SizedBox(height: 28),
              LaneButton(
                label: app.showContinue ? 'Continue' : 'Play',
                primary: true,
                onTap: () {
                  if (app.showContinue) {
                    app.continuePlay();
                  } else {
                    app.playFirst();
                  }
                },
              ),
              const SizedBox(height: 12),
              LaneButton(label: 'Level map', onTap: () => app.go(AppScreen.map)),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class LeaveAppSheet extends StatelessWidget {
  const LeaveAppSheet({super.key, required this.onYes, required this.onNo});

  final VoidCallback onYes;
  final VoidCallback onNo;

  @override
  Widget build(BuildContext context) {
    return LaneSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Leave Umbrella Sort?', style: TextStyle(color: LanePalette.cream, fontSize: 20)),
          const SizedBox(height: 14),
          LaneButton(label: 'Yes', primary: true, onTap: onYes),
          const SizedBox(height: 8),
          LaneButton(label: 'No', onTap: onNo),
        ],
      ),
    );
  }
}
