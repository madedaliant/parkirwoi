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

  /// Tarif per jam, dibulatkan ke atas, minimum 1 jam.
  int feeAt(DateTime now) {
    final minutes = durationAt(now).inMinutes;
    var hours = (minutes + 59) ~/ 60;
    if (hours < 1) hours = 1;
    return hours * type.hourlyRate;
  }
}
