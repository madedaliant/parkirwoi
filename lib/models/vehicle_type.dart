import 'package:flutter/material.dart';

/// Jenis kendaraan beserta tarif per jam dan kapasitas slot.
enum VehicleType {
  mobil(
    label: 'Mobil',
    icon: Icons.directions_car_outlined,
    hourlyRate: 5000,
    capacity: 5,
  ),
  motor(
    label: 'Motor',
    icon: Icons.two_wheeler_outlined,
    hourlyRate: 2000,
    capacity: 7,
  );

  const VehicleType({
    required this.label,
    required this.icon,
    required this.hourlyRate,
    required this.capacity,
  });

  final String label;
  final IconData icon;

  /// Tarif per jam dalam rupiah.
  final int hourlyRate;

  /// Jumlah slot parkir.
  final int capacity;
}
