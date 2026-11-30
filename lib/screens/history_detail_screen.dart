import 'dart:math' as math;

import 'dart:async';

import 'package:flutter/material.dart';

import '../models/game_settings.dart';
import '../models/history_record.dart';
import '../services/database_service.dart';
import '../services/storage_service.dart';
import '../services/tts_service.dart';

class HistoryDetailScreen extends StatefulWidget {
  final HistoryRecord record;

  const HistoryDetailScreen({super.key, required this.record});

  static const _background = Color(0xFF131127);
  static const _card = Color(0xFF1E1C38);
  static const _purple = Color(0xFF7A40F2);
  static const _muted = Color(0xFFA5A3B8);

  @override
  State<HistoryDetailScreen> createState() => _HistoryDetailScreenState();
}

class _HistoryDetailScreenState extends State<HistoryDetailScreen> {
  final TtsService _tts = TtsService();
  int? _replayingQuestionId;
  int _replayIndex = -1;
  int _replayToken = 0;

  HistoryRecord get record => widget.record;

  bool get _supportsAudioReplay =>
      record.gameType == 'Number' && record.mode != GameMode.display;

  GameSpeed get _savedSpeed {
    final normalized = record.speed.toLowerCase().replaceAll(' ', '');
    return GameSpeed.values.firstWhere(
      (speed) => speed.name.toLowerCase() == normalized,
      orElse: () => GameSpeed.normal,
    );
  }

  int get _savedSpeedMs => switch (_savedSpeed) {
    GameSpeed.ultraFast => 500,
    GameSpeed.fast => 1000,
    GameSpeed.normal => 2000,
    GameSpeed.slow => 3000,
    GameSpeed.ultraSlow => 4500,
  };

  TtsVoiceGender get _savedVoiceGender =>
      record.voiceGender ?? StorageService.loadSettings().voiceGender;

  Future<void> _toggleReplay(HistoryQuestion question) async {
    if (_replayingQuestionId == question.id) {
      _stopReplay();
      return;
    }

    _stopReplay(updateUi: false);
    final token = ++_replayToken;
    setState(() {
      _replayingQuestionId = question.id;
      _replayIndex = 0;
    });

    await _tts.init();
    await _tts.setupVoice(_savedVoiceGender);
    if (!mounted || token != _replayToken) return;

    for (var index = 0; index < question.sequence.length; index++) {
      if (!mounted || token != _replayToken) return;
      setState(() => _replayIndex = index);
      _tts.speakNumber(question.sequence[index].toString(), _savedSpeed);

      final waitMs =
          _savedSpeedMs + (index < question.sequence.length - 1 ? 400 : 0);
      await Future<void>.delayed(Duration(milliseconds: waitMs));
    }

    if (mounted && token == _replayToken) {
      setState(() {
        _replayingQuestionId = null;
        _replayIndex = -1;
      });
    }
  }

  void _stopReplay({bool updateUi = true}) {
    _replayToken++;
    _tts.stop();
    if (updateUi && mounted) {
      setState(() {
        _replayingQuestionId = null;
        _replayIndex = -1;
      });
    } else {
      _replayingQuestionId = null;
      _replayIndex = -1;
    }
  }

  @override
  void dispose() {
    _replayToken++;
    _tts.stop();
    _tts.setupVoice(StorageService.loadSettings().voiceGender);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HistoryDetailScreen._background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact =
                constraints.maxWidth < 820 || constraints.maxHeight < 520;
            final horizontalPadding = compact ? 16.0 : 28.0;

            return FutureBuilder<List<HistoryQuestion>>(
              future: DatabaseService.getQuestionsForSession(record.id),
              builder: (context, snapshot) {
                final questions = snapshot.data ?? const <HistoryQuestion>[];
                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          compact ? 10 : 18,
                          horizontalPadding,
                          8,
                        ),
                        child: _Header(record: record, compact: compact),
                      ),
                    ),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const SliverFillRemaining(
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (questions.isEmpty)
                      const SliverFillRemaining(
                        child: Center(
                          child: Text(
                            'No question details are available for this session.',
                            style: TextStyle(color: HistoryDetailScreen._muted),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          10,
                          horizontalPadding,
                          28,
                        ),
                        sliver: SliverList.separated(
                          itemCount: questions.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final question = questions[index];
                            return Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 1180,
                                ),
                                child: record.gameType == 'Beads'
                                    ? _BeadsQuestionCard(
                                        question: question,
                                        questionNumber: index + 1,
                                        digits: record.digits,
                                      )
                                    : _NumberQuestionCard(
                                        question: question,
                                        questionNumber: index + 1,
                                        canReplay: _supportsAudioReplay,
                                        isReplaying:
                                            _replayingQuestionId == question.id,
                                        replayIndex:
                                            _replayingQuestionId == question.id
                                            ? _replayIndex
                                            : -1,
                                        onReplay: () => _toggleReplay(question),
                                      ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final HistoryRecord record;
  final bool compact;

  const _Header({required this.record, required this.compact});

  @override
  Widget build(BuildContext context) {
    final isBeads = record.gameType == 'Beads';
    final mode = switch (record.mode.name) {
      'audio' => 'Audio Only',
      'display' => 'Display Only',
      _ => 'Audio + Display',
    };
    final tags = isBeads
        ? <String>[
            '${record.digits}-Bead Group',
            '${record.count} Flashes',
            record.operation,
            record.speed,
          ]
        : <String>[
            mode,
            '${record.digits} digits',
            '${record.count} numbers',
            record.operation,
            record.speed,
          ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: HistoryDetailScreen._card,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${record.gameType} History',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: compact ? 20 : 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _formatDateTime(record.datetime),
                        style: const TextStyle(
                          color: HistoryDetailScreen._muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                _SummaryPill(
                  icon: Icons.description_outlined,
                  text:
                      '${record.questionsPlayed} question${record.questionsPlayed == 1 ? '' : 's'}',
                ),
                if (!compact) ...[
                  const SizedBox(width: 10),
                  _SummaryPill(
                    icon: Icons.access_time,
                    text: _duration(record.durationInSeconds),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < tags.length; i++)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: i == 0
                          ? HistoryDetailScreen._purple
                          : Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Text(
                      tags[i],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (compact)
                  _SummaryPill(
                    icon: Icons.access_time,
                    text: _duration(record.durationInSeconds),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(color: Colors.white12),
          ],
        ),
      ),
    );
  }

  static String _formatDateTime(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return value;
    final hour = date.hour == 0
        ? 12
        : (date.hour > 12 ? date.hour - 12 : date.hour);
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '${_month(date.month)} ${date.day}, ${date.year}  •  $hour:$minute $period';
  }

  static String _month(int month) => const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][month - 1];

  static String _duration(int seconds) =>
      seconds >= 60 ? '${seconds ~/ 60}m ${seconds % 60}s' : '${seconds}s';
}

class _SummaryPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SummaryPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: HistoryDetailScreen._card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: HistoryDetailScreen._muted, size: 15),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: HistoryDetailScreen._muted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberQuestionCard extends StatelessWidget {
  final HistoryQuestion question;
  final int questionNumber;
  final bool canReplay;
  final bool isReplaying;
  final int replayIndex;
  final VoidCallback onReplay;

  const _NumberQuestionCard({
    required this.question,
    required this.questionNumber,
    required this.canReplay,
    required this.isReplaying,
    required this.replayIndex,
    required this.onReplay,
  });

  @override
  Widget build(BuildContext context) {
    final expression = _expression(question.sequence, question.answer);
    return _QuestionShell(
      questionNumber: questionNumber,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 650;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (canReplay) ...[
                Row(
                  children: [
                    FilledButton.icon(
                      onPressed: onReplay,
                      style: FilledButton.styleFrom(
                        backgroundColor: isReplaying
                            ? const Color(0xFFFF4F7B)
                            : HistoryDetailScreen._purple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 11,
                        ),
                      ),
                      icon: Icon(
                        isReplaying
                            ? Icons.stop_rounded
                            : Icons.volume_up_rounded,
                        size: 19,
                      ),
                      label: Text(
                        isReplaying ? 'Stop' : 'Replay Sequence',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (isReplaying) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Playing ${replayIndex + 1} / ${question.sequence.length}',
                          style: const TextStyle(
                            color: HistoryDetailScreen._muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
              ],
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 14 : 24,
                  vertical: compact ? 18 : 26,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF14132A),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF34305A)),
                ),
                child: Text(
                  expression,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 23 : 32,
                    fontWeight: FontWeight.bold,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static String _expression(List<int> values, int answer) {
    if (values.isEmpty) return '= $answer';
    final buffer = StringBuffer(values.first);
    for (final value in values.skip(1)) {
      buffer.write(value < 0 ? '  −  ${value.abs()}' : '  +  $value');
    }
    buffer.write('  =  $answer');
    return buffer.toString();
  }
}

class _BeadsQuestionCard extends StatelessWidget {
  final HistoryQuestion question;
  final int questionNumber;
  final int digits;

  const _BeadsQuestionCard({
    required this.question,
    required this.questionNumber,
    required this.digits,
  });

  @override
  Widget build(BuildContext context) {
    return _QuestionShell(
      questionNumber: questionNumber,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 218,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF14132A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF34305A)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (
                    var index = 0;
                    index < question.sequence.length;
                    index++
                  ) ...[
                    if (index > 0)
                      _OperationBadge(
                        symbol: question.sequence[index] < 0 ? '−' : '+',
                      ),
                    _BeadValueCard(
                      value: question.sequence[index].abs(),
                      digits: digits,
                    ),
                  ],
                  const _OperationBadge(symbol: '='),
                  _AnswerValueCard(answer: question.answer),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionShell extends StatelessWidget {
  final int questionNumber;
  final Widget child;

  const _QuestionShell({required this.questionNumber, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HistoryDetailScreen._card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Question $questionNumber',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _OperationBadge extends StatelessWidget {
  final String symbol;

  const _OperationBadge({required this.symbol});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: symbol == '−'
            ? const Color(0xFFFF4F7B)
            : HistoryDetailScreen._purple,
        shape: BoxShape.circle,
      ),
      child: Text(
        symbol,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _BeadValueCard extends StatelessWidget {
  final int value;
  final int digits;

  const _BeadValueCard({required this.value, required this.digits});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: math.max(148, digits * 44).toDouble(),
      height: 184,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      decoration: BoxDecoration(
        color: const Color(0xFF211936),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF463B6E)),
      ),
      child: Column(
        children: [
          Expanded(
            child: CustomPaint(
              painter: _MiniSorobanPainter(value: value, minColumns: digits),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '$value',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnswerValueCard extends StatelessWidget {
  final int answer;

  const _AnswerValueCard({required this.answer});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 92),
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: HistoryDetailScreen._purple.withValues(alpha: 0.24),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: HistoryDetailScreen._purple),
      ),
      child: Text(
        '$answer',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 23,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _MiniSorobanPainter extends CustomPainter {
  final int value;
  final int minColumns;

  const _MiniSorobanPainter({required this.value, required this.minColumns});

  @override
  void paint(Canvas canvas, Size size) {
    final digits = value.toString().padLeft(minColumns, '0').split('');
    final columns = digits.length;
    final frame = RRect.fromRectAndRadius(
      Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      frame,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = const Color(0xFFFFA53B),
    );

    final beamY = size.height * 0.38;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(7, beamY - 3.5, size.width - 14, 7),
        const Radius.circular(4),
      ),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFC46A), Color(0xFFC85C16)],
        ).createShader(Rect.fromLTWH(0, beamY - 4, size.width, 8)),
    );

    final columnWidth = (size.width - 12) / columns;
    for (var index = 0; index < columns; index++) {
      final x = 6 + columnWidth * (index + 0.5);
      final digit = int.parse(digits[index]);
      canvas.drawLine(
        Offset(x, 7),
        Offset(x, size.height - 7),
        Paint()
          ..strokeWidth = 3
          ..color = const Color(0xFFE18A35),
      );

      final beadWidth = math.min(columnWidth * 0.78, 32.0);
      final beadHeight = math.min(size.height * 0.10, 13.0);
      final beadStep = beadHeight + 3.0;
      final upperY = digit >= 5 ? beamY - beadHeight - 6 : 12.0;
      _drawBead(
        canvas,
        Rect.fromCenter(
          center: Offset(x, upperY + beadHeight / 2),
          width: beadWidth,
          height: beadHeight,
        ),
        const Color(0xFFFFC52B),
        const Color(0xFFFF8A00),
      );

      final activeLower = digit % 5;
      for (var bead = 0; bead < 4; bead++) {
        final isActive = bead < activeLower;
        final y = isActive
            ? beamY + 6 + bead * beadStep
            : size.height - 10 - beadHeight - (3 - bead) * beadStep;
        _drawBead(
          canvas,
          Rect.fromCenter(
            center: Offset(x, y + beadHeight / 2),
            width: beadWidth,
            height: beadHeight,
          ),
          const Color(0xFFB778FF),
          const Color(0xFF6730D8),
        );
      }
    }
  }

  void _drawBead(Canvas canvas, Rect rect, Color top, Color bottom) {
    final path = Path()
      ..moveTo(rect.left + rect.width * 0.18, rect.top)
      ..lineTo(rect.right - rect.width * 0.18, rect.top)
      ..lineTo(rect.right, rect.center.dy)
      ..lineTo(rect.right - rect.width * 0.18, rect.bottom)
      ..lineTo(rect.left + rect.width * 0.18, rect.bottom)
      ..lineTo(rect.left, rect.center.dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(rect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Colors.black.withValues(alpha: 0.52),
    );
    canvas.drawLine(
      Offset(rect.left + rect.width * 0.27, rect.top + 2),
      Offset(rect.right - rect.width * 0.27, rect.top + 2),
      Paint()
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.46),
    );
  }

  @override
  bool shouldRepaint(covariant _MiniSorobanPainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.minColumns != minColumns;
}
