import 'vehicle_type.dart';

enum ActivityKind { masuk, keluar }

/// Catatan aktivitas masuk/keluar untuk daftar "Aktivitas terbaru".
class ParkingActivity {
  const ParkingActivity({
    required this.plate,
    required this.type,
    required this.kind,
    required this.time,
    this.fee = 0,
  });

  final String plate;
  final VehicleType type;
  final ActivityKind kind;
  final DateTime time;
  final int fee;
}
