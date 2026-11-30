import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_design/models/game_settings.dart';
import 'package:flutter_ui_design/models/history_record.dart';
import 'package:flutter_ui_design/utils/history_export.dart';

void main() {
  const session = HistoryRecord(
    id: 'session-1',
    datetime: '2026-11-02 10:00:00',
    digits: 2,
    count: 3,
    speed: 'Fast',
    mode: GameMode.both,
    sequence: [10, 20, -5],
    answer: 25,
    username: 'Kid, "One"',
    questionsPlayed: 2,
    durationInSeconds: 12,
    operation: 'Mixed',
    voiceGender: TtsVoiceGender.female,
  );

  test('creates one export row for every stored question', () {
    final rows = buildHistoryExportRows(
      const [session],
      {
        session.id: const [
          HistoryQuestion(
            id: 1,
            sessionId: 'session-1',
            datetime: '2026-11-02 10:00:00',
            sequence: [10, 20, -5],
            answer: 25,
          ),
          HistoryQuestion(
            id: 2,
            sessionId: 'session-1',
            datetime: '2026-11-02 10:00:05',
            sequence: [30, -10, 7],
            answer: 27,
          ),
        ],
      },
    );

    expect(rows, hasLength(2));
    expect(rows.map((row) => row.questionNumber), [1, 2]);
    expect(rows.map((row) => row.question.answer), [25, 27]);
    expect(rows.first.values[5], 'Audio + Display');
  });

  test('CSV cells safely escape commas and quotes', () {
    expect(csvCell(session.username), '"Kid, ""One"""');
  });
}
