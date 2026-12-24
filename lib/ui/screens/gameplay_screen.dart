import 'dart:math';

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
  late final AnimationController stuckShake;
  late final AnimationController stuckNotice;
  int? shakeRack;
  bool shakeAll = false;
  bool stuckAnnounced = false;
  bool inputLocked = false;

  AppController get app => widget.app;

  @override
  void initState() {
    super.initState();
    open = AnimationController(vsync: this, duration: const Duration(milliseconds: 280))..value = 1;
    shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 160));
    stuckShake = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    stuckNotice = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
    widget.onBindBack?.call(_handleBack);
    _syncStuckFeedback();
  }

  @override
  void didUpdateWidget(covariant GameplayScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncStuckFeedback();
  }

  void _syncStuckFeedback() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final stuck = app.attempt?.stuck ?? false;
      if (stuck && !stuckAnnounced) {
        setState(() {
          stuckAnnounced = true;
          shakeAll = true;
          shakeRack = null;
        });
        stuckNotice.forward(from: 0);
        if (!app.save.reduceMotion) {
          stuckShake.forward(from: 0);
        }
      } else if (!stuck && stuckAnnounced) {
        setState(() {
          stuckAnnounced = false;
          shakeAll = false;
        });
        stuckNotice.reverse();
      }
    });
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
    setState(() => paused = true);
  }

  @override
  void dispose() {
    open.dispose();
    shake.dispose();
    stuckShake.dispose();
    stuckNotice.dispose();
    super.dispose();
  }

  void _tapRack(int index) {
    final attempt = app.attempt;
    if (attempt == null || paused || inputLocked || attempt.won) return;
    if (attempt.stuck && rewardAsk == null) return;
    app.tapRackNow(index);
    if (!mounted) return;
    final eventWait = app.attempt;
    if (eventWait == null) return;
    var dirty = false;
    if (eventWait.hintBar.startsWith('Same') ||
        eventWait.hintBar == 'Lift that wrap first.') {
      shakeRack = index;
      shake.forward(from: 0);
      dirty = true;
    }
    if (eventWait.board.racks.asMap().keys.any(eventWait.board.isRackComplete)) {
      if (!app.save.reduceMotion) {
        open.forward(from: 0);
      } else {
        open.value = 1;
      }
      dirty = true;
    }
    _syncStuckFeedback();
    if (dirty) setState(() {});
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

    final dim = paused || attempt.won || restartAsk || rewardAsk != null ? 0.45 : (app.coachDim ? 0.28 : 0.0);

    return RainLayer(
      reduceMotion: app.save.reduceMotion,
      dim: dim,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 380 || constraints.maxHeight < 680;
            return Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(compact ? 10 : 14, compact ? 4 : 8, compact ? 10 : 14, 0),
                  child: Row(
                    children: [
                      LaneOrb(
                        icon: Icons.pause_rounded,
                        label: 'Pause',
                        onTap: () => setState(() => paused = true),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              'Level ${attempt.level.id}',
                              style: TextStyle(
                                color: const Color(0xFFE8EEF4),
                                fontSize: compact ? 18 : 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Moves ${attempt.moveCount}',
                              style: const TextStyle(color: Color(0xFFB7C2CC), fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 54),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([open, shake, stuckShake, stuckNotice]),
                    builder: (context, _) {
                      final shakingAll = shakeAll && stuckShake.isAnimating;
                      return BoardView(
                        attempt: attempt,
                        colorMarks: app.save.colorMarks,
                        reduceMotion: app.save.reduceMotion,
                        openT: open.value,
                        shakeRack: shakeRack,
                        shakeAll: shakingAll,
                        shakeT: shakingAll
                            ? sin(stuckShake.value * pi * 8) * 7
                            : (shake.isAnimating ? sin(shake.value * pi * 6) * 6 : 0),
                        onRackTap: _tapRack,
                        onPavementTap: () {
                          app.tapPavementNow();
                          setState(() {});
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(compact ? 12 : 24, 0, compact ? 12 : 24, compact ? 6 : 10),
                  child: Text(
                    attempt.hintBar,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: const Color(0xFFD5DEE6), fontSize: compact ? 13 : 14),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(12, 0, 12, compact ? 8 : 14),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      LanePill(
                        label: 'Undo',
                        semanticLabel: 'Undo ${attempt.undosLeft}',
                        badge: '${attempt.undosLeft}',
                        onTap: () async {
                          if (attempt.undosLeft > 0) {
                            await app.undo();
                          } else if (attempt.canEarnUndo) {
                            setState(() => rewardAsk = RewardKind.extraUndo);
                          } else {
                            attempt.hintBar = 'No undos left. Restart is free.';
                          }
                          setState(() {});
                          _syncStuckFeedback();
                        },
                      ),
                      LanePill(
                        label: 'Restart',
                        semanticLabel: 'Restart',
                        onTap: () => setState(() => restartAsk = true),
                      ),
                      LanePill(
                        label: 'Hint',
                        semanticLabel: attempt.hintsLeft > 0 ? 'Hint ${attempt.hintsLeft}' : 'Hint',
                        badge: '${attempt.hintsLeft}',
                        accent: true,
                        onTap: () async {
                          if (attempt.hintsLeft > 0) {
                            await app.hint();
                          } else if (attempt.canEarnHint) {
                            setState(() => rewardAsk = RewardKind.extraHint);
                          }
                          setState(() {});
                        },
                      ),
                      if (!attempt.extraRackUsed)
                        LanePill(
                          label: 'Extra tube',
                          semanticLabel: 'Extra tube',
                          onTap: () async {
                            if (app.save.adsRemoved) {
                              await app.watchFor(RewardKind.extraRack);
                            } else {
                              setState(() => rewardAsk = RewardKind.extraRack);
                            }
                            setState(() {});
                            _syncStuckFeedback();
                          },
                        ),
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
            if ((attempt.stuck && !attempt.won) || stuckNotice.value > 0)
              IgnorePointer(
                child: Center(
                  child: FadeTransition(
                    opacity: stuckNotice,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 28),
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xE012181E),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0x33E8EEF4)),
                      ),
                      child: const Text(
                        'No moves left',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFE8EEF4),
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (rewardAsk != null) _rewardSheet(rewardAsk!),
          ],
            );
          },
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
              _syncStuckFeedback();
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
            const Text('Under par.', style: TextStyle(color: LanePalette.gold)),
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

  Widget _rewardSheet(RewardKind kind) {
    final title = switch (kind) {
      RewardKind.extraRack => 'Add an empty tube',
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
              _syncStuckFeedback();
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
