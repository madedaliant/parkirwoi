import 'vehicle_type.dart';

/// Satu kendaraan yang sedang terparkir.
class ParkingEntry {
  ParkingEntry({
    required this.plate,
    required this.type,
    required this.entryTime,
  });

  final String plate;
  final VehicleType type;
  final DateTime entryTime;

  Duration durationAt(DateTime now) {
    final d = now.difference(entryTime);
    return d.isNegative ? Duration.zero : d;
  }

  /// Sepuluh menit pertama gratis; setelahnya biaya dibulatkan per jam.
  int feeAt(DateTime now) {
    final duration = durationAt(now);
    if (duration <= const Duration(minutes: 10)) return 0;

    const hourInMicroseconds = Duration.microsecondsPerHour;
    final elapsedMicroseconds = duration.inMicroseconds;
    final hours =
        (elapsedMicroseconds + hourInMicroseconds - 1) ~/ hourInMicroseconds;
    final fee = type.hourlyRate + (hours - 1) * type.additionalHourlyRate;
    return fee.clamp(0, type.maxFee).toInt();
  }
}
