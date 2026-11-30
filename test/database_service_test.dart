import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_design/models/game_settings.dart';
import 'package:flutter_ui_design/models/history_record.dart';
import 'package:flutter_ui_design/services/database_service.dart';

void main() {
  late Directory testDirectory;

  setUp(() async {
    testDirectory = await Directory.systemTemp.createTemp('mga_history_test_');
    await DatabaseService.init(
      overridePath: '${testDirectory.path}${Platform.pathSeparator}history.db',
    );
  });

  tearDown(() async {
    await DatabaseService.close();
    await testDirectory.delete(recursive: true);
  });

  test('a session retains every practice question', () async {
    const first = HistoryRecord(
      id: 'session-1',
      datetime: '2026-11-02 10:00:00',
      digits: 2,
      count: 3,
      speed: 'Normal',
      mode: GameMode.audio,
      sequence: [10, 20, -5],
      answer: 25,
      username: 'Test',
      questionsPlayed: 1,
      operation: 'Mixed',
      voiceGender: TtsVoiceGender.male,
    );
    const second = HistoryRecord(
      id: 'session-1',
      datetime: '2026-11-02 10:00:05',
      digits: 2,
      count: 3,
      speed: 'Normal',
      mode: GameMode.audio,
      sequence: [30, -10, 7],
      answer: 27,
      username: 'Test',
      questionsPlayed: 2,
      operation: 'Mixed',
      voiceGender: TtsVoiceGender.male,
    );

    await DatabaseService.insertRecord(first);
    await DatabaseService.insertRecord(second);

    final sessions = await DatabaseService.getAllRecords();
    final questions = await DatabaseService.getQuestionsForSession('session-1');
    expect(sessions, hasLength(1));
    expect(sessions.single.questionsPlayed, 2);
    expect(questions, hasLength(2));
    expect(questions.map((question) => question.answer), [25, 27]);
  });
}
