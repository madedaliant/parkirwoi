import 'package:flutter/widgets.dart';

import 'parking_controller.dart';

/// Menyediakan [ParkingController] ke seluruh widget tree.
/// Widget yang memakai [of] otomatis rebuild saat data berubah.
class ParkingScope extends InheritedNotifier<ParkingController> {
  const ParkingScope({
    super.key,
    required ParkingController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Dipakai di dalam `build` (ikut rebuild saat data berubah).
  static ParkingController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ParkingScope>();
    assert(scope != null, 'ParkingScope tidak ditemukan di widget tree.');
    return scope!.notifier!;
  }

  /// Dipakai di callback (onTap dsb.) tanpa mendaftarkan dependensi.
  static ParkingController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<ParkingScope>();
    assert(scope != null, 'ParkingScope tidak ditemukan di widget tree.');
    return scope!.notifier!;
  }
}
