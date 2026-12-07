import 'dart:async';

import 'package:flutter/material.dart';

import 'data/parking_controller.dart';
import 'data/parking_scope.dart';
import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

class ParkirWoiApp extends StatefulWidget {
  const ParkirWoiApp({super.key, this.controller, this.testData = false});

  /// Opsional: injeksi controller (berguna untuk test).
  final ParkingController? controller;
  final bool testData;

  @override
  State<ParkirWoiApp> createState() => _ParkirWoiAppState();
}

class _ParkirWoiAppState extends State<ParkirWoiApp> {
  late Future<ParkingController> _controllerFuture;
  ParkingController? _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controllerFuture = widget.controller != null
        ? Future.value(widget.controller)
        : ParkingController.open(testData: widget.testData);
  }

  @override
  void dispose() {
    if (_ownsController && _controller != null) {
      unawaited(_controller!.close());
    }
    super.dispose();
  }

  void _retryDatabaseOpen() {
    setState(() {
      _controllerFuture = ParkingController.open(testData: widget.testData);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ParkingController>(
      future: _controllerFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return MaterialApp(
            title: 'ParkirWoi',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            home: _DatabaseError(
              message: '${snapshot.error}',
              onRetry: _retryDatabaseOpen,
            ),
          );
        }
        if (!snapshot.hasData) {
          return MaterialApp(
            title: 'ParkirWoi',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            home: const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        _controller = snapshot.data!;
        return ParkingScope(
          controller: _controller!,
          child: MaterialApp(
            title: 'ParkirWoi',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            home: const HomeShell(),
          ),
        );
      },
    );
  }
}

class _DatabaseError extends StatelessWidget {
  const _DatabaseError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Database parkir tidak dapat dibuka.',
                style: TextStyle(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onRetry,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
