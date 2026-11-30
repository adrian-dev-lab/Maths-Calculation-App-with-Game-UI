import 'dart:convert';
import 'dart:io' show Platform;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider/path_provider.dart';
import '../models/history_record.dart';
import '../models/game_settings.dart';

class DatabaseService {
  static late Database _db;

  static Future<void> init({String? overridePath}) async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final String path;
    if (overridePath != null) {
      path = overridePath;
    } else {
      final databasesPath =
          Platform.isWindows || Platform.isLinux || Platform.isMacOS
          ? (await getApplicationSupportDirectory()).path
          : await getDatabasesPath();
      path = join(databasesPath, 'flash_anzan_history.db');
    }

    _db = await openDatabase(
      path,
      version: 7,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE history (
            id TEXT PRIMARY KEY,
            datetime TEXT,
            digits INTEGER,
            count INTEGER,
            speed TEXT,
            mode TEXT,
            sequence TEXT,
            answer INTEGER,
            username TEXT,
            gameType TEXT,
            questionsPlayed INTEGER,
            durationInSeconds INTEGER,
            operation TEXT,
            voiceGender TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE history_questions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            sessionId TEXT NOT NULL,
            datetime TEXT NOT NULL,
            sequence TEXT NOT NULL,
            answer INTEGER NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_history_questions_session '
          'ON history_questions(sessionId, id)',
        );
      },
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE history ADD COLUMN gameType TEXT DEFAULT "Number"',
          );
        }
        if (oldVersion < 3) {
          await db.execute(
            'ALTER TABLE history ADD COLUMN questionsPlayed INTEGER DEFAULT 1',
          );
          await db.execute(
            'ALTER TABLE history ADD COLUMN durationInSeconds INTEGER DEFAULT 0',
          );
        }
        if (oldVersion < 4) {
          await db.execute(
            'ALTER TABLE history ADD COLUMN operation TEXT DEFAULT "Addition"',
          );
        }
        if (oldVersion < 5) {
          await db.execute('''
            CREATE TABLE history_questions (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              sessionId TEXT NOT NULL,
              datetime TEXT NOT NULL,
              sequence TEXT NOT NULL,
              answer INTEGER NOT NULL
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_history_questions_session '
            'ON history_questions(sessionId, id)',
          );
          // Older sessions only retained their latest question. Preserve that
          // available question so existing history still opens in Details.
          await db.execute('''
            INSERT INTO history_questions (sessionId, datetime, sequence, answer)
            SELECT id, datetime, sequence, answer FROM history
          ''');
        }
        if (oldVersion < 6) {
          await db.execute('ALTER TABLE history ADD COLUMN voiceGender TEXT');
        }
        if (oldVersion < 7) {
          final numberSessions = await db.query(
            'history',
            columns: ['id', 'sequence'],
            where: 'gameType = ? OR gameType = ?',
            whereArgs: ['Number', 'Number Calculation'],
          );

          for (final session in numberSessions) {
            final sessionId = session['id'] as String;
            final questions = await db.query(
              'history_questions',
              columns: ['sequence'],
              where: 'sessionId = ?',
              whereArgs: [sessionId],
            );
            final storedSequences = questions.isEmpty
                ? <Object?>[session['sequence']]
                : questions.map((question) => question['sequence']);

            var hasSubtraction = false;
            for (final storedSequence in storedSequences) {
              if (storedSequence is! String) continue;
              final values = List<int>.from(jsonDecode(storedSequence) as List);
              if (values.any((number) => number < 0)) {
                hasSubtraction = true;
                break;
              }
            }

            await db.update(
              'history',
              {'operation': hasSubtraction ? 'Mixed' : 'Addition'},
              where: 'id = ?',
              whereArgs: [sessionId],
            );
          }
        }
      },
    );
  }

  static Future<void> close() async {
    await _db.close();
  }

  static Future<void> insertRecord(HistoryRecord record) async {
    final values = {
      'id': record.id,
      'datetime': record.datetime,
      'digits': record.digits,
      'count': record.count,
      'speed': record.speed,
      'mode': record.mode.name,
      'sequence': jsonEncode(record.sequence),
      'answer': record.answer,
      'username': record.username,
      'gameType': record.gameType,
      'questionsPlayed': record.questionsPlayed,
      'durationInSeconds': record.durationInSeconds,
      'operation': record.operation,
      'voiceGender': record.voiceGender?.name,
    };

    await _db.transaction((txn) async {
      final existing = await txn.query(
        'history',
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [record.id],
        limit: 1,
      );
      if (existing.isEmpty) {
        await txn.insert('history', values);
      } else {
        await txn.update(
          'history',
          values,
          where: 'id = ?',
          whereArgs: [record.id],
        );
      }

      await txn.insert('history_questions', {
        'sessionId': record.id,
        'datetime': record.datetime,
        'sequence': jsonEncode(record.sequence),
        'answer': record.answer,
      });
    });
  }

  static Future<List<HistoryQuestion>> getQuestionsForSession(
    String sessionId,
  ) async {
    final maps = await _db.query(
      'history_questions',
      where: 'sessionId = ?',
      whereArgs: [sessionId],
      orderBy: 'id ASC',
    );

    return maps.map((map) {
      return HistoryQuestion(
        id: map['id'] as int,
        sessionId: map['sessionId'] as String,
        datetime: map['datetime'] as String,
        sequence: List<int>.from(jsonDecode(map['sequence'] as String) as List),
        answer: map['answer'] as int,
      );
    }).toList();
  }

  static Future<List<HistoryRecord>> getAllRecords() async {
    final List<Map<String, dynamic>> maps = await _db.query(
      'history',
      orderBy: 'datetime DESC',
    );

    return List.generate(maps.length, (i) {
      final modeStr = maps[i]['mode'] as String;
      final mode = GameMode.values.firstWhere(
        (e) => e.name == modeStr,
        orElse: () => GameMode.both,
      );
      final sequenceList = List<int>.from(
        jsonDecode(maps[i]['sequence'] as String),
      );

      return HistoryRecord(
        id: maps[i]['id'] as String,
        datetime: maps[i]['datetime'] as String,
        digits: maps[i]['digits'] as int,
        count: maps[i]['count'] as int,
        speed: maps[i]['speed'] as String,
        mode: mode,
        sequence: sequenceList,
        answer: maps[i]['answer'] as int,
        username: maps[i]['username'] as String,
        gameType: (maps[i]['gameType'] as String? ?? 'Number').replaceAll(
          ' Calculation',
          '',
        ),
        questionsPlayed: maps[i]['questionsPlayed'] as int? ?? 1,
        durationInSeconds: maps[i]['durationInSeconds'] as int? ?? 0,
        operation: maps[i]['operation'] as String? ?? 'Addition',
        voiceGender: _voiceGenderFromName(maps[i]['voiceGender'] as String?),
      );
    });
  }

  static TtsVoiceGender? _voiceGenderFromName(String? value) {
    if (value == null) return null;
    for (final gender in TtsVoiceGender.values) {
      if (gender.name == value) return gender;
    }
    return null;
  }

  static Future<int> getRecordsCount() async {
    final count = Sqflite.firstIntValue(
      await _db.rawQuery('SELECT COUNT(*) FROM history'),
    );
    return count ?? 0;
  }

  static Future<ProfileStats> getProfileStats() async {
    final records = await getAllRecords();

    int gamesPlayed = records.length;
    GameMode favoriteMode = GameMode.display;
    int currentStreak = 0;

    if (records.isNotEmpty) {
      // Calculate favorite mode
      final modeCounts = <GameMode, int>{
        GameMode.audio: 0,
        GameMode.display: 0,
        GameMode.both: 0,
      };
      for (var r in records) {
        modeCounts[r.mode] = (modeCounts[r.mode] ?? 0) + 1;
      }
      favoriteMode = modeCounts.entries
          .reduce((a, b) => a.value > b.value ? a : b)
          .key;

      // Calculate streak
      final dates = records
          .map((r) => r.datetime.split(' ')[0])
          .toSet()
          .toList();
      dates.sort((a, b) => b.compareTo(a)); // Descending

      final today = DateTime.now();
      final todayStr =
          "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
      final yesterday = today.subtract(const Duration(days: 1));
      final yesterdayStr =
          "${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}";

      if (dates.isNotEmpty &&
          (dates[0] == todayStr || dates[0] == yesterdayStr)) {
        currentStreak = 1;
        DateTime currentDate = DateTime.parse(dates[0]);
        for (int i = 1; i < dates.length; i++) {
          final nextExpected = currentDate.subtract(const Duration(days: 1));
          final nextExpectedStr =
              "${nextExpected.year}-${nextExpected.month.toString().padLeft(2, '0')}-${nextExpected.day.toString().padLeft(2, '0')}";
          if (dates[i] == nextExpectedStr) {
            currentStreak++;
            currentDate = nextExpected;
          } else {
            break;
          }
        }
      }
    }

    return ProfileStats(
      gamesPlayed: gamesPlayed,
      favoriteMode: favoriteMode,
      currentStreak: currentStreak,
    );
  }
}

class ProfileStats {
  final int gamesPlayed;
  final GameMode favoriteMode;
  final int currentStreak;

  ProfileStats({
    required this.gamesPlayed,
    required this.favoriteMode,
    required this.currentStreak,
  });
}
