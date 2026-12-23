import 'package:material_ui/material_ui.dart';

import '../../ads/ads_backend.dart';
import '../../game/level_pack.dart';
import '../../paint/street_painter.dart';
import '../../state/app_controller.dart';
import '../../theme/lane_palette.dart';
import '../widgets/board_view.dart';
import '../widgets/lane_button.dart';
import '../widgets/lane_sheet.dart';
import 'settings_screen.dart';

class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key, required this.app, this.onBindBack});

  final AppController app;
  final void Function(VoidCallback handler)? onBindBack;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> with TickerProviderStateMixin {
  bool paused = false;
  bool restartAsk = false;
  bool settingsOverPause = false;
  RewardKind? rewardAsk;
  late final AnimationController open;
  late final AnimationController shake;
  int? shakeRack;
  bool inputLocked = false;

  AppController get app => widget.app;

  @override
  void initState() {
    super.initState();
    open = AnimationController(vsync: this, duration: const Duration(milliseconds: 280))..value = 1;
    shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 160));
    widget.onBindBack?.call(_handleBack);
  }

  void _handleBack() {
    if (rewardAsk != null) {
      setState(() => rewardAsk = null);
      return;
    }
    if (restartAsk) {
      setState(() => restartAsk = false);
      return;
    }
    if (settingsOverPause) {
      setState(() => settingsOverPause = false);
      return;
    }
    if (paused) {
      setState(() => paused = false);
      return;
    }
    if (app.attempt?.won ?? false) {
      app.leaveToMap();
      return;
    }
    if (app.attempt?.stuck ?? false) {
      app.discardStuckAndLeave(toMap: true);
      return;
    }
    setState(() => paused = true);
  }

  @override
  void dispose() {
    open.dispose();
    shake.dispose();
    super.dispose();
  }

  Future<void> _tapRack(int index) async {
    final attempt = app.attempt;
    if (attempt == null || paused || inputLocked || attempt.won) return;
    if (attempt.stuck && rewardAsk == null) return;
    await app.tapRack(index);
    if (!mounted) return;
    final eventWait = app.attempt;
    if (eventWait == null) return;
    if (eventWait.hintBar.startsWith('Same') ||
        eventWait.hintBar == 'Lift that paper first.') {
      shakeRack = index;
      await shake.forward(from: 0);
    }
    if (eventWait.board.racks.any((rack) => rack.isComplete(eventWait.board.capacity))) {
      if (!app.save.reduceMotion) {
        await open.forward(from: 0);
      } else {
        open.value = 1;
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final attempt = app.attempt;
    if (attempt == null) {
      return RainLayer(
        reduceMotion: app.save.reduceMotion,
        child: Center(
          child: LaneButton(label: 'Back to map', onTap: () => app.go(AppScreen.map)),
        ),
      );
    }

    final dim = paused || attempt.won || attempt.stuck || restartAsk || rewardAsk != null ? 0.45 : (app.coachDim ? 0.28 : 0.0);

    return RainLayer(
      reduceMotion: app.save.reduceMotion,
      dim: dim,
      child: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                  child: Row(
                    children: [
                      LaneButton(label: 'Pause', expand: false, onTap: () => setState(() => paused = true)),
                      Expanded(
                        child: Column(
                          children: [
                            Text('Level ${attempt.level.id}', style: const TextStyle(color: LanePalette.cream, fontSize: 20)),
                            Text('Moves ${attempt.moveCount}', style: const TextStyle(color: LanePalette.creamDim)),
                          ],
                        ),
                      ),
                      LaneButton(
                        label: attempt.hintsLeft > 0 ? 'Hint ${attempt.hintsLeft}' : 'Hint',
                        expand: false,
                        onTap: () async {
                          if (attempt.hintsLeft > 0) {
                            await app.hint();
                          } else if (attempt.canEarnHint) {
                            setState(() => rewardAsk = RewardKind.extraHint);
                          }
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: BoardView(
                    attempt: attempt,
                    colorMarks: app.save.colorMarks,
                    reduceMotion: app.save.reduceMotion,
                    openT: open.value,
                    shakeRack: shakeRack,
                    shakeT: shake.isAnimating ? (shake.value * 10 - 5) : 0,
                    onRackTap: _tapRack,
                    onPavementTap: () async {
                      await app.tapPavement();
                      setState(() {});
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Text(
                    attempt.hintBar,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: LanePalette.cream, fontSize: 15),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: LaneButton(
                          label: 'Undo ${attempt.undosLeft}',
                          onTap: () async {
                            if (attempt.undosLeft > 0) {
                              await app.undo();
                            } else if (attempt.canEarnUndo) {
                              setState(() => rewardAsk = RewardKind.extraUndo);
                            } else {
                              attempt.hintBar = 'No undos left. Restart is free.';
                            }
                            setState(() {});
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: LaneButton(
                          label: 'Restart',
                          onTap: () => setState(() => restartAsk = true),
                        ),
                      ),
                      if (!attempt.extraRackUsed) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: LaneButton(
                            label: 'Extra rack',
                            onTap: () async {
                              if (app.save.adsRemoved) {
                                await app.watchFor(RewardKind.extraRack);
                              } else {
                                setState(() => rewardAsk = RewardKind.extraRack);
                              }
                              setState(() {});
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (paused && !settingsOverPause) _pauseSheet(attempt),
            if (settingsOverPause)
              SettingsScreen(
                app: app,
                embedded: true,
                onClose: () => setState(() => settingsOverPause = false),
              ),
            if (restartAsk) _restartSheet(),
            if (attempt.won) _winSheet(attempt),
            if (attempt.stuck && !attempt.won) _stuckSheet(attempt),
            if (rewardAsk != null) _rewardSheet(rewardAsk!),
          ],
        ),
      ),
    );
  }

  Widget _pauseSheet(dynamic attempt) {
    return LaneSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Paused.', style: TextStyle(color: LanePalette.cream, fontSize: 22)),
          Text('Level ${attempt.level.id}  ·  Moves ${attempt.moveCount}', style: const TextStyle(color: LanePalette.creamDim)),
          const SizedBox(height: 12),
          LaneButton(label: 'Resume', primary: true, onTap: () => setState(() => paused = false)),
          const SizedBox(height: 8),
          LaneButton(label: 'Restart', onTap: () => setState(() { paused = false; restartAsk = true; })),
          const SizedBox(height: 8),
          LaneButton(
            label: 'Settings',
            onTap: () {
              app.settingsReturn = AppScreen.play;
              setState(() => settingsOverPause = true);
            },
          ),
          const SizedBox(height: 8),
          LaneButton(label: 'Map', onTap: () => app.leaveToMap()),
          const SizedBox(height: 8),
          LaneButton(label: 'Home', onTap: () => app.leaveToHome()),
        ],
      ),
    );
  }

  Widget _restartSheet() {
    return LaneSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Set this level out again?', style: TextStyle(color: LanePalette.cream, fontSize: 18)),
          const SizedBox(height: 12),
          LaneButton(
            label: 'Restart',
            primary: true,
            onTap: () async {
              await app.restartLevel();
              setState(() => restartAsk = false);
            },
          ),
          const SizedBox(height: 8),
          LaneButton(label: 'Keep sorting', onTap: () => setState(() => restartAsk = false)),
        ],
      ),
    );
  }

  Widget _winSheet(dynamic attempt) {
    final best = app.save.levels[attempt.level.id]?.bestMoves;
    final underPar = attempt.moveCount <= attempt.level.par;
    return LaneSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Level ${attempt.level.id} finished', style: const TextStyle(color: LanePalette.cream, fontSize: 22)),
          const SizedBox(height: 6),
          Text('${attempt.moveCount} moves', style: const TextStyle(color: LanePalette.creamDim, fontSize: 16)),
          if (underPar)
            const Text('Under the lane’s count.', style: TextStyle(color: LanePalette.gold)),
          if (best != null && best < attempt.moveCount)
            Text('Best $best', style: const TextStyle(color: LanePalette.gold)),
          const SizedBox(height: 12),
          LaneButton(
            label: attempt.level.id >= shippedLevelCount ? 'Back to map' : 'Next level',
            primary: true,
            onTap: () {
              if (attempt.level.id >= shippedLevelCount) {
                app.leaveToMap();
              } else {
                app.nextLevel();
              }
            },
          ),
          const SizedBox(height: 8),
          LaneButton(label: 'Replay', onTap: () => app.replayLevel()),
          const SizedBox(height: 8),
          LaneButton(label: 'Map', onTap: () => app.leaveToMap()),
          const SizedBox(height: 8),
          LaneButton(label: 'Home', onTap: () => app.leaveToHome()),
        ],
      ),
    );
  }

  Widget _stuckSheet(dynamic attempt) {
    return LaneSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('No moves left.', style: TextStyle(color: LanePalette.cream, fontSize: 22)),
          const SizedBox(height: 6),
          Text(
            attempt.undosLeft > 0
                ? 'Undo a step, or set the stands out again.'
                : 'Restart to sort again.',
            style: const TextStyle(color: LanePalette.creamDim),
          ),
          const SizedBox(height: 12),
          if (attempt.moveCount > 0 && attempt.undosLeft > 0)
            LaneButton(
              label: 'Undo',
              onTap: () async {
                await app.undo();
                setState(() {});
              },
            ),
          if (attempt.moveCount > 0 && attempt.undosLeft <= 0 && attempt.canEarnUndo) ...[
            const SizedBox(height: 8),
            LaneButton(
              label: 'Undo — watch',
              onTap: () => setState(() => rewardAsk = RewardKind.extraUndo),
            ),
          ],
          if (!attempt.extraRackUsed) ...[
            const SizedBox(height: 8),
            LaneButton(
              label: 'Add an empty rack',
              onTap: () async {
                if (app.save.adsRemoved) {
                  await app.watchFor(RewardKind.extraRack);
                } else {
                  setState(() => rewardAsk = RewardKind.extraRack);
                }
                setState(() {});
              },
            ),
          ],
          const SizedBox(height: 8),
          LaneButton(
            label: 'Restart',
            primary: true,
            onTap: () async {
              await app.restartLevel();
              setState(() {});
            },
          ),
          const SizedBox(height: 8),
          LaneButton(label: 'Map', onTap: () => app.discardStuckAndLeave(toMap: true)),
        ],
      ),
    );
  }

  Widget _rewardSheet(RewardKind kind) {
    final title = switch (kind) {
      RewardKind.extraRack => 'Add an empty rack',
      RewardKind.extraUndo => 'One more undo',
      RewardKind.extraHint => 'One more hint',
    };
    return LaneSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: const TextStyle(color: LanePalette.cream, fontSize: 20)),
          const SizedBox(height: 8),
          const Text(
            'Watch a short ad to get this help. You can also keep playing without it.',
            textAlign: TextAlign.center,
            style: TextStyle(color: LanePalette.creamDim),
          ),
          const SizedBox(height: 12),
          LaneButton(
            label: 'Watch',
            primary: true,
            onTap: () async {
              final ok = await app.watchFor(kind);
              if (!mounted) return;
              setState(() => rewardAsk = null);
              if (ok && kind == RewardKind.extraUndo) {
                await app.undo();
              }
              if (ok && kind == RewardKind.extraHint) {
                await app.hint();
              }
              setState(() {});
            },
          ),
          const SizedBox(height: 8),
          LaneButton(label: 'No thanks', onTap: () => setState(() => rewardAsk = null)),
          if (!app.save.adsRemoved)
            TextButton(
              onPressed: () => app.openShop(from: AppScreen.play),
              child: const Text('Remove ads', style: TextStyle(color: LanePalette.gold)),
            ),
        ],
      ),
    );
  }
}
