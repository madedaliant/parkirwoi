import 'package:flutter/material.dart';

/// Jenis kendaraan beserta tarif per jam dan kapasitas slot.
enum VehicleType {
  mobil(
    label: 'Mobil',
    icon: Icons.directions_car_outlined,
    hourlyRate: 5000,
    additionalHourlyRate: 3000,
    maxFee: 30000,
    capacity: 5,
  ),
  motor(
    label: 'Motor',
    icon: Icons.two_wheeler_outlined,
    hourlyRate: 2000,
    additionalHourlyRate: 1000,
    maxFee: 10000,
    capacity: 7,
  );

  const VehicleType({
    required this.label,
    required this.icon,
    required this.hourlyRate,
    required this.additionalHourlyRate,
    required this.maxFee,
    required this.capacity,
  });

  final String label;
  final IconData icon;

  /// Tarif untuk jam pertama dalam rupiah.
  final int hourlyRate;

  /// Tarif untuk setiap jam setelah jam pertama dalam rupiah.
  final int additionalHourlyRate;

  /// Batas biaya untuk satu sesi parkir dalam rupiah.
  final int maxFee;

  /// Jumlah slot parkir.
  final int capacity;
}
