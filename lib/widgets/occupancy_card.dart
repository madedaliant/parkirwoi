import 'package:flutter/material.dart';

import '../data/parking_controller.dart';
import '../models/vehicle_type.dart';
import '../theme/app_theme.dart';

/// Kartu navy "Okupansi parkir" di dashboard.
class OccupancyCard extends StatelessWidget {
  const OccupancyCard({super.key, required this.parking});

  final ParkingController parking;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.lime,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'OKUPANSI PARKIR',
                style: TextStyle(
                  color: AppColors.lime,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final type in VehicleType.values) ...[
                if (type != VehicleType.values.first) const SizedBox(width: 10),
                Expanded(
                  child: _OccupancyTile(
                    type: type,
                    used: parking.occupied(type),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _OccupancyTile extends StatelessWidget {
  const _OccupancyTile({required this.type, required this.used});

  final VehicleType type;
  final int used;

  @override
  Widget build(BuildContext context) {
    final fraction = (used / type.capacity).clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navyTile,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(type.icon, size: 22, color: const Color(0xFFB9BDF5)),
              const SizedBox(width: 8),
              Text(
                type.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$used',
                style: const TextStyle(
                  color: AppColors.lime,
                  fontSize: 48,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '/ ${type.capacity} slot',
                  style: const TextStyle(color: Color(0xFFC9CBF0), fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 6,
              backgroundColor: const Color(0x33FFFFFF),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.lime),
            ),
          ),
        ],
      ),
    );
  }
}
