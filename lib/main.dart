import 'package:flutter/material.dart';

import 'app.dart';

void main() {
  runApp(
    const ParkirWoiApp(
      testData: bool.fromEnvironment('PARKIRWOI_TEST_DATA'),
    ),
  );
}
