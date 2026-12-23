class LevelRecord {
  LevelRecord({this.won = false, this.bestMoves});

  bool won;
  int? bestMoves;

  Map<String, Object?> toJson() => {'won': won, 'bestMoves': bestMoves};

  factory LevelRecord.fromJson(Map<String, Object?> json) {
    return LevelRecord(
      won: json['won'] as bool? ?? false,
      bestMoves: json['bestMoves'] as int?,
    );
  }
}

class PlayerSave {
  PlayerSave({
    this.version = 1,
    this.musicOn = true,
    this.effectsOn = true,
    this.hapticsOn = true,
    this.colorMarks = false,
    this.reduceMotion = false,
    this.highestUnlocked = 1,
    Map<int, LevelRecord>? levels,
    this.adsRemoved = false,
    this.firstLaunchCompleted = false,
    Set<String>? coachesShown,
    this.attemptJson,
    this.lastSaveFailed = false,
  })  : levels = levels ?? <int, LevelRecord>{},
        coachesShown = coachesShown ?? <String>{};

  int version;
  bool musicOn;
  bool effectsOn;
  bool hapticsOn;
  bool colorMarks;
  bool reduceMotion;
  int highestUnlocked;
  final Map<int, LevelRecord> levels;
  bool adsRemoved;
  bool firstLaunchCompleted;
  final Set<String> coachesShown;
  Map<String, Object?>? attemptJson;
  bool lastSaveFailed;

  bool get anyWin => levels.values.any((record) => record.won);

  int get lowestUnwonUnlocked {
    for (var i = 1; i <= highestUnlocked; i++) {
      if (!(levels[i]?.won ?? false)) return i;
    }
    return highestUnlocked;
  }

  bool isWon(int id) => levels[id]?.won ?? false;

  Map<String, Object?> toJson() => {
        'version': version,
        'musicOn': musicOn,
        'effectsOn': effectsOn,
        'hapticsOn': hapticsOn,
        'colorMarks': colorMarks,
        'reduceMotion': reduceMotion,
        'highestUnlocked': highestUnlocked,
        'levels': levels.map((key, value) => MapEntry('$key', value.toJson())),
        'adsRemoved': adsRemoved,
        'firstLaunchCompleted': firstLaunchCompleted,
        'coachesShown': coachesShown.toList(),
        'attempt': attemptJson,
      };

  factory PlayerSave.fromJson(Map<String, Object?> json) {
    final version = json['version'] as int? ?? 1;
    if (version > 1) {
      throw const FormatException('Save is from a newer build');
    }
    final levelsRaw = Map<String, Object?>.from(json['levels'] as Map? ?? {});
    final levels = <int, LevelRecord>{};
    levelsRaw.forEach((key, value) {
      levels[int.parse(key)] = LevelRecord.fromJson(
        Map<String, Object?>.from(value! as Map),
      );
    });
    return PlayerSave(
      version: 1,
      musicOn: json['musicOn'] as bool? ?? true,
      effectsOn: json['effectsOn'] as bool? ?? true,
      hapticsOn: json['hapticsOn'] as bool? ?? true,
      colorMarks: json['colorMarks'] as bool? ?? false,
      reduceMotion: json['reduceMotion'] as bool? ?? false,
      highestUnlocked: json['highestUnlocked'] as int? ?? 1,
      levels: levels,
      adsRemoved: json['adsRemoved'] as bool? ?? false,
      firstLaunchCompleted: json['firstLaunchCompleted'] as bool? ?? false,
      coachesShown: {...(json['coachesShown'] as List? ?? const []).cast<String>()},
      attemptJson: json['attempt'] == null
          ? null
          : Map<String, Object?>.from(json['attempt']! as Map),
    );
  }

  void recordWin(int levelId, int moves) {
    final record = levels.putIfAbsent(levelId, LevelRecord.new);
    record.won = true;
    if (record.bestMoves == null || moves < record.bestMoves!) {
      record.bestMoves = moves;
    }
    if (levelId >= highestUnlocked && levelId < 20) {
      highestUnlocked = levelId + 1;
    }
    if (levelId == 20) {
      highestUnlocked = 20;
    }
  }
}
