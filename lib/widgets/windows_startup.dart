import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';

/// Render a first frame before opening preferences and the history database.
class WindowsStartup extends StatefulWidget {
  const WindowsStartup({
    super.key,
    required this.initialize,
    required this.child,
  });
  final Future<void> Function() initialize;
  final Widget child;

  @override
  State<WindowsStartup> createState() => _WindowsStartupState();
}

class _WindowsStartupState extends State<WindowsStartup> {
  bool _ready = false;
  String? _error;
  String? _logPath;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  Future<void> _initialize() async {
    try {
      await widget.initialize().timeout(const Duration(seconds: 30));
      if (mounted) setState(() => _ready = true);
    } catch (error, stack) {
      if (mounted) setState(() => _error = error.toString());
      try {
        final base =
            Platform.environment['LOCALAPPDATA'] ?? Directory.systemTemp.path;
        final file = File('$base/Maths Genius Academy/MGA/logs/startup.log');
        await file.parent.create(recursive: true);
        await file.writeAsString(
          '${DateTime.now().toIso8601String()}\n$error\n$stack\n',
        );
        if (mounted) setState(() => _logPath = file.path);
      } catch (_) {
        // A read-only profile must not hide the original startup error.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) return widget.child;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _error == null ? 'Starting MGA…' : 'MGA could not start',
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(height: 24),
                if (_error == null) const CircularProgressIndicator(),
                if (_error != null) ...[
                  const Text(
                    'Close and reopen MGA. If this continues, send the error below to support. Your practice history has not been deleted.',
                  ),
                  const SizedBox(height: 16),
                  SelectableText(_error!),
                  if (_logPath != null) ...[
                    const SizedBox(height: 16),
                    SelectableText('Diagnostic log: $_logPath'),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
