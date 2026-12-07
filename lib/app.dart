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
  late final ParkingController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ??
        (widget.testData
            ? ParkingController.withTestData()
            : ParkingController());
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ParkingScope(
      controller: _controller,
      child: MaterialApp(
        title: 'ParkirWoi',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomeShell(),
      ),
    );
  }
}
