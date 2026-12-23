import 'package:material_ui/material_ui.dart';

import '../../paint/street_painter.dart';
import '../../state/app_controller.dart';
import '../../theme/lane_palette.dart';
import '../widgets/lane_button.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, required this.app});

  final AppController app;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  String? _line;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    return RainLayer(
      reduceMotion: app.save.reduceMotion,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => app.go(app.shopReturn),
                  icon: const Icon(Icons.arrow_back, color: LanePalette.cream),
                ),
                const Text('Shop', style: TextStyle(color: LanePalette.cream, fontSize: 22)),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Remove ads', style: TextStyle(color: LanePalette.gold, fontSize: 18)),
            const SizedBox(height: 8),
            const Text(
              'Removes rewarded ad offers. Hints, undos, and an extra rack still have to be earned in play, within the free amounts, and restart stays free.',
              style: TextStyle(color: LanePalette.creamDim, height: 1.35),
            ),
            const SizedBox(height: 8),
            const Text(
              'Store billing is a stub in this build. The purchase can be wired later. No production store keys are included.',
              style: TextStyle(color: LanePalette.creamDim, height: 1.35),
            ),
            const SizedBox(height: 12),
            if (app.save.adsRemoved)
              const Text('Ads are removed.', style: TextStyle(color: LanePalette.cream, fontSize: 16))
            else
              LaneButton(
                label: _busy ? 'Waiting…' : 'Remove ads',
                primary: true,
                onTap: _busy
                    ? null
                    : () async {
                        setState(() => _busy = true);
                        await app.buyRemoveAds();
                        setState(() {
                          _busy = false;
                          _line = app.save.adsRemoved ? 'Ads are removed.' : 'The purchase did not finish.';
                        });
                      },
              ),
            const SizedBox(height: 20),
            const Text('What ads are for', style: TextStyle(color: LanePalette.gold, fontSize: 18)),
            const SizedBox(height: 8),
            const Text('Extra empty rack, after the free stands.', style: TextStyle(color: LanePalette.creamDim)),
            const Text('Extra undo, after the free undos.', style: TextStyle(color: LanePalette.creamDim)),
            const Text('Extra hint, after the free hints.', style: TextStyle(color: LanePalette.creamDim)),
            const SizedBox(height: 16),
            LaneButton(
              label: 'Restore purchases',
              onTap: () async {
                final line = await app.restorePurchases();
                setState(() => _line = line);
              },
            ),
            if (_line != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(_line!, style: const TextStyle(color: LanePalette.gold)),
              ),
          ],
        ),
      ),
    );
  }
}
