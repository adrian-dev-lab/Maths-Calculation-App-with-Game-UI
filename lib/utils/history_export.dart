import '../models/game_settings.dart';
import '../models/history_record.dart';

class HistoryExportRow {
  final HistoryRecord session;
  final HistoryQuestion question;
  final int questionNumber;

  const HistoryExportRow({
    required this.session,
    required this.question,
    required this.questionNumber,
  });

  List<Object> get values => [
    session.id,
    questionNumber,
    session.username,
    question.datetime,
    session.gameType,
    exportMode(session.mode),
    session.speed,
    session.operation,
    session.digits,
    session.count,
    session.durationInSeconds,
    session.voiceGender?.name ?? '',
    question.answer,
    question.sequence.join(' | '),
  ];
}

const historyExportHeaders = <String>[
  'Session ID',
  'Question #',
  'Username',
  'Question Date',
  'Game Type',
  'Mode',
  'Speed',
  'Operation',
  'Digits / Group',
  'Display Count',
  'Session Duration (seconds)',
  'Voice Gender',
  'Answer',
  'Sequence',
];

String exportMode(GameMode mode) => switch (mode) {
  GameMode.audio => 'Audio Only',
  GameMode.display => 'Display Only',
  GameMode.both => 'Audio + Display',
};

String csvCell(Object? value) {
  final escaped = (value ?? '').toString().replaceAll('"', '""');
  return '"$escaped"';
}

List<HistoryExportRow> buildHistoryExportRows(
  List<HistoryRecord> records,
  Map<String, List<HistoryQuestion>> questionsBySession,
) {
  final rows = <HistoryExportRow>[];
  for (final record in records) {
    final storedQuestions = questionsBySession[record.id] ?? const [];
    final questions = storedQuestions.isEmpty
        ? [
            HistoryQuestion(
              id: 0,
              sessionId: record.id,
              datetime: record.datetime,
              sequence: record.sequence,
              answer: record.answer,
            ),
          ]
        : storedQuestions;
    for (var index = 0; index < questions.length; index++) {
      rows.add(
        HistoryExportRow(
          session: record,
          question: questions[index],
          questionNumber: index + 1,
        ),
      );
    }
  }
  return rows;
}
