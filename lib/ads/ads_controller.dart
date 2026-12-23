import 'package:material_ui/material_ui.dart';

import 'ads_backend.dart';
import 'ads_factory.dart';

class AdsController extends ChangeNotifier {
  AdsController({AdsBackend? backend}) : _backend = backend ?? createAdsBackend();

  final AdsBackend _backend;
  bool adsRemoved = false;
  bool busy = false;
  String? lastError;

  bool get supported => _backend.supported;

  Future<void> initialize({required bool adsRemoved}) async {
    this.adsRemoved = adsRemoved;
    if (!adsRemoved) {
      try {
        await _backend.initialize();
      } catch (_) {}
    }
    notifyListeners();
  }

  void setAdsRemoved(bool value) {
    adsRemoved = value;
    notifyListeners();
  }

  Widget? banner({required bool allowed}) {
    if (adsRemoved || !allowed) return null;
    return _backend.banner(visible: true);
  }

  Future<RewardResult> watchRewarded() async {
    if (adsRemoved) return RewardResult.earned;
    busy = true;
    lastError = null;
    notifyListeners();
    try {
      final result = await _backend.showRewarded();
      if (result == RewardResult.failed) {
        lastError = 'The extra help is not available.';
      }
      return result;
    } catch (_) {
      lastError = 'The extra help is not available.';
      return RewardResult.failed;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _backend.dispose();
    super.dispose();
  }
}
