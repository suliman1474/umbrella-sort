/// Local remove-ads stub. Wire a real store purchase here later.
class PurchaseStub {
  Future<PurchaseOutcome> buyRemoveAds() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return PurchaseOutcome.success;
  }

  Future<PurchaseOutcome> restore() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return PurchaseOutcome.restoredLocally;
  }
}

enum PurchaseOutcome { success, restoredLocally, nothingToRestore, failed }
