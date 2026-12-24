import 'package:material_ui/material_ui.dart';

enum RewardKind { extraRack, extraUndo, extraHint }

enum RewardResult { earned, dismissed, failed }

abstract class AdsBackend {
  bool get supported;
  Future<void> initialize();
  Future<RewardResult> showRewarded();
  Widget? banner({required bool visible});
  void dispose();
}
