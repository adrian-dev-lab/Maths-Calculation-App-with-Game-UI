import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_design/models/game_settings.dart';
import 'package:flutter_ui_design/screens/play_screen.dart';

void main() {
  for (final mode in GameMode.values) {
    testWidgets(
      'Android ${mode.name} renders successive flashes without layout errors',
      (tester) async {
        tester.view.resetPhysicalSize();
        tester.view.physicalSize = const Size(1280, 720);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        const channel = MethodChannel('flutter_tts');
        final calls = <String>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          (call) async {
            calls.add(call.method);
            return call.method == 'getVoices' ? [] : 1;
          },
        );
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: PlayScreen(
                settings: GameSettings.defaultSettings.copyWith(mode: mode),
                onBack: () {},
                onSettingsTap: () {},
              ),
            ),
          ),
        );
        await tester.tap(find.text('START'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
        await tester.pump(const Duration(milliseconds: 2000));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
        expect(find.text('RESET'), findsOneWidget);
        if (mode == GameMode.display) expect(calls, isEmpty);
        await tester.pumpWidget(const SizedBox());
        await tester.pump();
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        );
      },
    );
  }
}
