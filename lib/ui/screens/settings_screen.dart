import 'package:material_ui/material_ui.dart';

import '../../paint/street_painter.dart';
import '../../state/app_controller.dart';
import '../../theme/lane_palette.dart';
import '../widgets/lane_button.dart';
import '../widgets/lane_sheet.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.app, this.embedded = false, this.onClose});

  final AppController app;
  final bool embedded;
  final VoidCallback? onClose;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _credits = false;
  String? _restoreLine;

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final body = SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  if (widget.embedded) {
                    widget.onClose?.call();
                    return;
                  }
                  app.go(app.settingsReturn);
                },
                icon: const Icon(Icons.arrow_back, color: LanePalette.cream),
              ),
              const Text('Settings', style: TextStyle(color: LanePalette.cream, fontSize: 22)),
            ],
          ),
          _toggle('Music', app.save.musicOn, (v) => app.setFlag((s) => s.musicOn = v)),
          _toggle('Effects', app.save.effectsOn, (v) => app.setFlag((s) => s.effectsOn = v)),
          _toggle('Haptics', app.save.hapticsOn, (v) => app.setFlag((s) => s.hapticsOn = v)),
          _toggle('Color marks', app.save.colorMarks, (v) => app.setFlag((s) => s.colorMarks = v)),
          _toggle('Reduce motion', app.save.reduceMotion, (v) => app.setFlag((s) => s.reduceMotion = v)),
          const SizedBox(height: 12),
          Text(
            app.save.adsRemoved ? 'Ads are removed.' : 'Ads are on.',
            style: const TextStyle(color: LanePalette.creamDim),
          ),
          const SizedBox(height: 8),
          LaneButton(
            label: 'Restore purchases',
            onTap: () async {
              final line = await app.restorePurchases();
              setState(() => _restoreLine = line);
            },
          ),
          if (_restoreLine != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_restoreLine!, style: const TextStyle(color: LanePalette.gold)),
            ),
          const SizedBox(height: 8),
          LaneButton(label: 'Shop', onTap: () => app.openShop(from: AppScreen.settings)),
          const SizedBox(height: 16),
          LaneButton(
            label: app.resetArmed ? 'Clear levels and the lane' : 'Reset progress',
            onTap: () async {
              if (!app.resetArmed) {
                setState(() => app.resetArmed = true);
                return;
              }
              await app.resetProgress();
              setState(() {});
            },
          ),
          if (app.resetArmed)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Clear levels, the daily, and the lane? Sound settings and any remove-ads purchase stay.',
                style: TextStyle(color: LanePalette.creamDim),
              ),
            ),
          const SizedBox(height: 16),
          const Text('Version 1.0.0', style: TextStyle(color: LanePalette.creamDim)),
          LaneButton(label: 'Credits', onTap: () => setState(() => _credits = true)),
        ],
      ),
    );

    final stacked = Stack(
      children: [
        body,
        if (_credits)
          LaneSheet(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Umbrella Sort', style: TextStyle(color: LanePalette.cream, fontSize: 20)),
                const SizedBox(height: 8),
                const Text(
                  'A rainy street of iron racks and cloth canopies.',
                  style: TextStyle(color: LanePalette.creamDim),
                ),
                const SizedBox(height: 12),
                LaneButton(label: 'Close', onTap: () => setState(() => _credits = false)),
              ],
            ),
          ),
      ],
    );

    if (widget.embedded) return stacked;
    return RainLayer(reduceMotion: app.save.reduceMotion, child: stacked);
  }

  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(label, style: const TextStyle(color: LanePalette.cream)),
      value: value,
      activeThumbColor: LanePalette.gold,
      onChanged: onChanged,
    );
  }
}
