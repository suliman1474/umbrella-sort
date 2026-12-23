import 'package:material_ui/material_ui.dart';

import '../../state/app_controller.dart';
import '../../theme/lane_palette.dart';
import '../widgets/lane_button.dart';
import '../../paint/street_painter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.app});

  final AppController app;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _confirmFresh = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final started = DateTime.now();
    await widget.app.boot();
    final elapsed = DateTime.now().difference(started);
    const minHold = Duration(milliseconds: 1200);
    if (elapsed < minHold) {
      await Future<void>.delayed(minHold - elapsed);
    }
    if (!mounted) return;
    if (widget.app.splashError == null && widget.app.packReady) {
      widget.app.enterHome();
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    return RainLayer(
      reduceMotion: app.save.reduceMotion,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const Text(
                'Umbrella Sort',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: LanePalette.cream,
                  fontSize: 42,
                  fontWeight: FontWeight.w600,
                  shadows: [Shadow(color: Colors.black87, blurRadius: 12)],
                ),
              ),
              const SizedBox(height: 18),
              if (app.splashError == null)
                const LinearProgressIndicator(
                  minHeight: 3,
                  color: LanePalette.gold,
                  backgroundColor: Color(0x33F4E8D4),
                )
              else ...[
                Text(
                  app.splashError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: LanePalette.cream, fontSize: 16),
                ),
                const SizedBox(height: 16),
                LaneButton(label: 'Try again', primary: true, onTap: () async {
                  await app.retryBoot();
                  if (app.splashError == null) {
                    app.enterHome();
                  } else {
                    setState(() {});
                  }
                }),
                if (app.loadStatus.name == 'unreadable') ...[
                  const SizedBox(height: 10),
                  LaneButton(
                    label: _confirmFresh ? 'Wipe the last visit' : 'Start fresh',
                    onTap: () async {
                      if (!_confirmFresh) {
                        setState(() => _confirmFresh = true);
                        return;
                      }
                      await app.startFresh();
                      app.enterHome();
                    },
                  ),
                ],
              ],
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
