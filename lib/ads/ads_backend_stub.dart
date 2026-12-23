import 'package:material_ui/material_ui.dart';

import 'ads_backend.dart';

/// Web, desktop, and tests: no AdMob. Rewarded help is simulated so the flow stays testable.
class StubAdsBackend implements AdsBackend {
  @override
  bool get supported => false;

  @override
  Future<void> initialize() async {}

  @override
  Future<RewardResult> showRewarded() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return RewardResult.earned;
  }

  @override
  Widget? banner({required bool visible}) {
    if (!visible) return null;
    return const SizedBox(
      height: 50,
      child: ColoredBox(
        color: Color(0xCC101820),
        child: Center(
          child: Text(
            'Test banner  ·  Google test ads on phone',
            style: TextStyle(color: Color(0xFFD9CBB4), fontSize: 12),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {}
}

AdsBackend createAdsBackend() => StubAdsBackend();
