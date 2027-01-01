import 'dart:async';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';
import '../theme/vela_theme.dart';

enum _StartupStatus { waiting, connectionFailed, failed }

class StartupApp extends StatefulWidget {
  const StartupApp({required this.initialize, super.key});

  final Future<Widget> Function() initialize;

  @override
  State<StartupApp> createState() => _StartupAppState();
}

class _StartupAppState extends State<StartupApp> {
  Widget? _ready;
  bool _running = false;
  _StartupStatus _status = _StartupStatus.waiting;

  @override
  void initState() {
    super.initState();
    // Render the waiting state before opening storage or contacting the server.
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    if (!mounted || _running) return;
    setState(() {
      _running = true;
      _status = _StartupStatus.waiting;
    });
    Widget? ready;
    var status = _StartupStatus.waiting;
    try {
      ready = await widget.initialize();
    } catch (error, stack) {
      final connectionFailed =
          error is AuthRetryableFetchException ||
          error is SocketException ||
          error is TimeoutException;
      status = connectionFailed
          ? _StartupStatus.connectionFailed
          : _StartupStatus.failed;
      if (!connectionFailed) {
        // Service error messages can include response bodies or user content.
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: StateError('Startup failed (${error.runtimeType})'),
            stack: stack,
            library: 'BeLumia startup',
            context: ErrorDescription('while starting BeLumia'),
          ),
        );
      }
    }
    if (!mounted) return;
    setState(() {
      _ready = ready;
      _status = status;
      _running = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_ready case final ready?) return ready;
    return MaterialApp(
      title: 'BeLumia',
      theme: VelaTheme.light,
      darkTheme: VelaTheme.dark,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          final l = AppLocalizations.of(context);
          final theme = Theme.of(context);
          final waiting = _status == _StartupStatus.waiting;
          final message = switch (_status) {
            _StartupStatus.waiting => l.startupLoading,
            _StartupStatus.connectionFailed => l.startupConnectionFailed,
            _StartupStatus.failed => l.startupFailed,
          };
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (waiting) ...[
                          const ExcludeSemantics(
                            child: CircularProgressIndicator(),
                          ),
                          const SizedBox(height: 24),
                        ],
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            message,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: waiting
                                  ? theme.colorScheme.onSurface
                                  : theme.colorScheme.error,
                            ),
                          ),
                        ),
                        if (!waiting) ...[
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: _running ? null : _start,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(160, 52),
                            ),
                            child: Text(l.startupRetry),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
