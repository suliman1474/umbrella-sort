import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umbrella_sort/game/attempt.dart';
import 'package:umbrella_sort/game/level_pack.dart';
import 'package:umbrella_sort/save/player_save.dart';
import 'package:umbrella_sort/save/save_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('save round trip keeps unlocks and settings', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SaveStore();
    final save = PlayerSave(highestUnlocked: 4, musicOn: false, adsRemoved: true);
    save.recordWin(3, 12);
    expect(await store.write(save), isTrue);
    final loaded = await store.load();
    expect(loaded.status, SaveLoadStatus.ok);
    expect(loaded.save!.musicOn, isFalse);
    expect(loaded.save!.adsRemoved, isTrue);
    expect(loaded.save!.isWon(3), isTrue);
    expect(loaded.save!.levels[3]!.bestMoves, 12);
  });

  test('selecting a tube keeps its liquid in place', () {
    final attempt = Attempt.start(levelById(1)!, adsRemoved: true);
    expect(attempt.tapRack(0), 'lift');
    expect(attempt.heldFrom, 0);
    expect(attempt.board.racks[0].pieces.length, 3);

    final saved = attempt.toJson();
    final savedRacks = (saved['board'] as Map)['racks'] as List;
    expect((savedRacks[0] as Map)['ids'], hasLength(3));
  });
}
