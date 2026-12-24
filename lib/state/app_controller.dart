import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';


import '../ads/ads_backend.dart';
import '../ads/ads_controller.dart';
import '../audio/lane_audio.dart';
import '../game/attempt.dart';
import '../game/level_def.dart';
import '../game/level_pack.dart';
import '../save/player_save.dart';
import '../save/save_store.dart';
import '../shop/purchase_stub.dart';

enum AppScreen { splash, home, map, play, settings, shop }

class AppController extends ChangeNotifier {
  AppController({
    SaveStore? store,
    AdsController? ads,
    LaneAudio? audio,
    PurchaseStub? purchases,
  })  : store = store ?? SaveStore(),
        ads = ads ?? AdsController(),
        audio = audio ?? LaneAudio(),
        purchases = purchases ?? PurchaseStub();

  final SaveStore store;
  final AdsController ads;
  final LaneAudio audio;
  final PurchaseStub purchases;

  PlayerSave save = PlayerSave();
  AppScreen screen = AppScreen.splash;
  AppScreen settingsReturn = AppScreen.home;
  AppScreen shopReturn = AppScreen.home;
  Attempt? attempt;
  SaveLoadStatus loadStatus = SaveLoadStatus.fresh;
  bool packReady = true;
  String? splashError;
  bool leavePrompt = false;
  bool resetArmed = false;
  int? pendingLevelId;
  String coachLine = '';
  bool coachDim = false;

  LevelDef? get currentLevel =>
      attempt == null ? null : levelById(attempt!.level.id);

  Future<void> boot() async {
    packReady = chapter1Levels.length == shippedLevelCount;
    if (!packReady) {
      splashError = 'The tubes are not ready.';
      notifyListeners();
      return;
    }
    final result = await store.load();
    loadStatus = result.status;
    if (result.status == SaveLoadStatus.unreadable) {
      splashError = 'The last visit could not be read.';
      notifyListeners();
      return;
    }
    save = result.save ?? PlayerSave();
    await _afterLoad();
  }

  Future<void> retryBoot() async {
    splashError = null;
    await boot();
  }

  Future<void> startFresh() async {
    await store.wipe();
    save = PlayerSave();
    splashError = null;
    await _afterLoad();
  }

  Future<void> _afterLoad() async {
    save.musicOn = false;
    await audio.apply(music: false, effects: save.effectsOn);
    await ads.initialize(adsRemoved: save.adsRemoved);
    save.firstLaunchCompleted = true;
    await persist();
    notifyListeners();
  }

  void enterHome() {
    screen = AppScreen.home;
    notifyListeners();
    _applyCaptureQuery();
  }

  Future<void> _applyCaptureQuery() async {
    if (!kIsWeb) return;
    final capture = Uri.base.queryParameters['capture'];
    if (capture == null) return;
    if (capture == 'level') {
      await openLevel(1, replay: true);
    } else if (capture == 'win') {
      await openLevel(1, replay: true);
      final current = attempt;
      if (current == null) return;
      for (final move in current.level.solution) {
        current.tapRack(move.from);
        current.tapRack(move.to);
      }
      save.recordWin(current.level.id, current.moveCount);
      notifyListeners();
    }
  }

  Future<void> persist() async {
    save.attemptJson = attempt?.toJson();
    final ok = await store.write(save);
    final failed = !ok;
    if (save.lastSaveFailed != failed) {
      save.lastSaveFailed = failed;
      notifyListeners();
    } else {
      save.lastSaveFailed = failed;
    }
  }

  void go(AppScreen next) {
    screen = next;
    notifyListeners();
  }

  void openSettings({AppScreen? from}) {
    settingsReturn = from ?? screen;
    screen = AppScreen.settings;
    notifyListeners();
  }

  void openShop({AppScreen? from}) {
    shopReturn = from ?? screen;
    screen = AppScreen.shop;
    notifyListeners();
  }

  String get homeStatus {
    if (attempt != null) return 'Level ${attempt!.level.id}';
    if (!save.anyWin) return 'The tubes are waiting.';
    if (save.highestUnlocked >= shippedLevelCount &&
        save.isWon(shippedLevelCount) &&
        save.attemptJson == null) {
      return 'This stretch is finished.';
    }
    return 'Level ${save.lowestUnwonUnlocked}';
  }

  bool get showContinue => save.anyWin || attempt != null || save.attemptJson != null;

  Future<void> playFirst() => openLevel(1);

  Future<void> continuePlay() async {
    if (attempt != null) {
      screen = AppScreen.play;
      notifyListeners();
      return;
    }
    if (save.attemptJson != null) {
      final id = save.attemptJson!['levelId'] as int? ?? 1;
      final level = levelById(id);
      if (level != null) {
        final restored = Attempt.fromJson(
          save.attemptJson!,
          level,
          adsRemoved: save.adsRemoved,
        );
        if (restored != null) {
          attempt = restored;
          screen = AppScreen.play;
          notifyListeners();
          return;
        }
      }
    }
    if (save.isWon(shippedLevelCount) && save.lowestUnwonUnlocked == shippedLevelCount) {
      screen = AppScreen.map;
      notifyListeners();
      return;
    }
    await openLevel(save.lowestUnwonUnlocked.clamp(1, shippedLevelCount));
  }

  Future<void> openLevel(int id, {bool replay = false}) async {
    final level = levelById(id);
    if (level == null) return;
    if (id > save.highestUnlocked && !save.isWon(id)) return;
    if (!replay &&
        attempt != null &&
        attempt!.level.id != id &&
        attempt!.moveCount > 0) {
      pendingLevelId = id;
      notifyListeners();
      return;
    }
    if (save.attemptJson != null &&
        attempt == null &&
        (save.attemptJson!['levelId'] as int?) != id) {
      pendingLevelId = id;
      notifyListeners();
      return;
    }
    attempt = Attempt.start(level, adsRemoved: save.adsRemoved);
    _applyCoach();
    screen = AppScreen.play;
    await persist();
  }

  Future<void> confirmLeaveAttempt() async {
    final id = pendingLevelId;
    pendingLevelId = null;
    attempt = null;
    save.attemptJson = null;
    if (id != null) {
      await openLevel(id, replay: true);
    } else {
      notifyListeners();
    }
  }

  void stayOnAttempt() {
    pendingLevelId = null;
    notifyListeners();
  }

  Future<void> handlePlayEvent(String event) async {
    final current = attempt;
    if (current == null) return;
    switch (event) {
      case 'lift':
        unawaited(audio.play('lift'));
        _haptic(HapticFeedback.lightImpact);
        if (current.level.id == 1 && current.moveCount == 0) {
          coachLine = 'Pour onto the same color, or into an empty tube.';
          coachDim = false;
        }
        if (current.board.revealedIds.isNotEmpty &&
            !save.coachesShown.contains('sleeve') &&
            current.level.id >= 8) {
          save.coachesShown.add('sleeve');
          current.hintBar = 'The wrap hid its color.';
        }
      case 'drop':
        unawaited(audio.play('drop'));
        _haptic(HapticFeedback.mediumImpact);
      case 'complete':
        unawaited(audio.play('open'));
        _haptic(HapticFeedback.heavyImpact);
      case 'illegal':
        unawaited(audio.play('illegal'));
        _haptic(HapticFeedback.mediumImpact);
      case 'cancel':
        unawaited(audio.play('cancel'));
      case 'undo':
        unawaited(audio.play('undo'));
      case 'win':
        unawaited(audio.play('open'));
        save.recordWin(current.level.id, current.moveCount);
        save.attemptJson = null;
      case 'stuck':
        break;
    }
    notifyListeners();
    if (event != 'win') {
      unawaited(persist());
    } else {
      attempt = current;
      save.attemptJson = null;
      unawaited(store.write(save));
    }
  }

  void tapRackNow(int index) {
    final current = attempt;
    if (current == null || current.won || current.stuck) return;
    final event = current.tapRack(index);
    unawaited(handlePlayEvent(event));
  }

  void tapPavementNow() {
    final current = attempt;
    if (current == null) return;
    final event = current.tapPavement();
    unawaited(handlePlayEvent(event));
  }

  Future<void> tapRack(int index) async {
    tapRackNow(index);
  }

  Future<void> tapPavement() async {
    tapPavementNow();
  }

  Future<void> undo() async {
    final current = attempt;
    if (current == null) return;
    if (current.undosLeft <= 0) {
      current.hintBar = 'No undos left. Restart is free.';
      notifyListeners();
      return;
    }
    final event = current.undo();
    await handlePlayEvent(event);
  }

  Future<void> hint() async {
    final current = attempt;
    if (current == null || current.won || current.stuck) return;
    if (current.hintsLeft <= 0) {
      notifyListeners();
      return;
    }
    current.requestHint();
    await persist();
    notifyListeners();
  }

  Future<void> restartLevel() async {
    attempt?.restart(adsRemoved: save.adsRemoved);
    _applyCoach();
    await persist();
  }

  Future<bool> watchFor(RewardKind kind) async {
    final current = attempt;
    if (current == null) return false;
    if (save.adsRemoved) {
      _grant(kind);
      await persist();
      return true;
    }
    final result = await ads.watchRewarded();
    if (result != RewardResult.earned) {
      current.hintBar = ads.lastError ?? 'The extra help is not available.';
      notifyListeners();
      return false;
    }
    _grant(kind);
    await persist();
    return true;
  }

  void _grant(RewardKind kind) {
    final current = attempt;
    if (current == null) return;
    switch (kind) {
      case RewardKind.extraUndo:
        current.grantUndo();
      case RewardKind.extraHint:
        current.grantHintCharge();
      case RewardKind.extraRack:
        current.addExtraRack();
    }
  }

  Future<void> leaveToMap() async {
    await persist();
    screen = AppScreen.map;
    notifyListeners();
  }

  Future<void> leaveToHome() async {
    await persist();
    screen = AppScreen.home;
    notifyListeners();
  }

  Future<void> discardStuckAndLeave({required bool toMap}) async {
    attempt = null;
    save.attemptJson = null;
    await persist();
    screen = toMap ? AppScreen.map : AppScreen.home;
  }

  Future<void> nextLevel() async {
    final id = attempt?.level.id ?? 1;
    attempt = null;
    if (id >= shippedLevelCount) {
      screen = AppScreen.map;
      await persist();
      return;
    }
    await openLevel(id + 1, replay: true);
  }

  Future<void> replayLevel() async {
    final id = attempt?.level.id ?? 1;
    await openLevel(id, replay: true);
  }

  Future<void> setFlag(void Function(PlayerSave save) update) async {
    update(save);
    save.musicOn = false;
    await audio.apply(music: false, effects: save.effectsOn);
    await persist();
  }

  Future<void> resetProgress() async {
    final settings = PlayerSave(
      musicOn: save.musicOn,
      effectsOn: save.effectsOn,
      hapticsOn: save.hapticsOn,
      colorMarks: save.colorMarks,
      reduceMotion: save.reduceMotion,
      adsRemoved: save.adsRemoved,
      firstLaunchCompleted: true,
    );
    save = settings;
    attempt = null;
    resetArmed = false;
    await persist();
  }

  Future<void> buyRemoveAds() async {
    final outcome = await purchases.buyRemoveAds();
    if (outcome == PurchaseOutcome.success) {
      save.adsRemoved = true;
      ads.setAdsRemoved(true);
      await persist();
    }
  }

  Future<String> restorePurchases() async {
    if (save.adsRemoved) return 'Ads are removed.';
    return 'No purchase to restore.';
  }

  void _applyCoach() {
    coachLine = '';
    coachDim = false;
    final current = attempt;
    if (current == null) return;
    if (current.level.id == 1 && !save.coachesShown.contains('lift')) {
      coachLine = 'Tap a tube, then tap the destination.';
      coachDim = true;
      save.coachesShown.add('lift');
    } else if (current.level.id == 4 && !save.coachesShown.contains('full')) {
      coachLine = 'A tube is finished when it is full of one color.';
      save.coachesShown.add('full');
    } else if (current.level.id == 8 && !save.coachesShown.contains('sleeve-intro')) {
      save.coachesShown.add('sleeve-intro');
    }
    if (coachLine.isNotEmpty) {
      current.hintBar = coachLine;
    }
  }

  void _haptic(Future<void> Function() fn) {
    if (!save.hapticsOn || kIsWeb) return;
    fn();
  }

  bool get bannerAllowed {
    if (save.adsRemoved) return false;
    if (screen == AppScreen.splash || screen == AppScreen.play) return false;
    return screen == AppScreen.home ||
        screen == AppScreen.map ||
        screen == AppScreen.shop ||
        screen == AppScreen.settings;
  }
}
