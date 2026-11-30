import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_design/widgets/windows_startup.dart';

void main() {
  testWidgets('renders loading before initialization then opens app', (
    tester,
  ) async {
    final pending = Completer<void>();
    await tester.pumpWidget(
      WindowsStartup(
        initialize: () => pending.future,
        child: const MaterialApp(home: Text('Ready')),
      ),
    );
    expect(find.text('Starting MGA…'), findsOneWidget);
    expect(find.text('Ready'), findsNothing);
    pending.complete();
    await tester.pump();
    expect(find.text('Ready'), findsOneWidget);
  });

  testWidgets('startup failure shows error and does not enter app', (
    tester,
  ) async {
    await tester.pumpWidget(
      WindowsStartup(
        initialize: () async => throw StateError('Database unavailable'),
        child: const MaterialApp(home: Text('Ready')),
      ),
    );
    await tester.pump();
    expect(find.text('MGA could not start'), findsOneWidget);
    expect(find.textContaining('Database unavailable'), findsOneWidget);
    expect(find.text('Ready'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hung initialization shows error after timeout', (tester) async {
    final pending = Completer<void>();
    await tester.pumpWidget(
      WindowsStartup(
        initialize: () => pending.future,
        child: const MaterialApp(home: Text('Ready')),
      ),
    );
    await tester.pump(const Duration(seconds: 31));
    await tester.pump();
    expect(find.text('MGA could not start'), findsOneWidget);
    pending.complete();
    await tester.pump();
    expect(find.text('Ready'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
