import 'package:flutter/material.dart';

import '../data/parking_scope.dart';
import '../models/vehicle_type.dart';
import '../sheets/check_out_sheet.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/page_scaffold.dart';

/// Halaman 2: Kendaraan terparkir. Ketuk baris untuk memproses kendaraan keluar.
class ParkedScreen extends StatefulWidget {
  const ParkedScreen({super.key});

  @override
  State<ParkedScreen> createState() => _ParkedScreenState();
}

class _ParkedScreenState extends State<ParkedScreen> {
  VehicleType? _filter; // null = Semua

  @override
  Widget build(BuildContext context) {
    final parking = ParkingScope.of(context);
    final entries = parking.parkedOf(_filter);

    return PageScaffold(
      title: 'Kendaraan terparkir',
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChip(
                label: 'Semua · ${parking.totalParked}',
                selected: _filter == null,
                onTap: () => setState(() => _filter = null),
              ),
              for (final type in VehicleType.values) ...[
                const SizedBox(width: 8),
                _FilterChip(
                  label: '${type.label} · ${parking.occupied(type)}',
                  selected: _filter == type,
                  onTap: () => setState(() => _filter = type),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            SectionTitle('Sedang parkir'),
            Text(
              'Tarif per jam',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AppCard(
          child: entries.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Tidak ada kendaraan di kategori ini.',
                    style: AppText.rowSubtitle,
                  ),
                )
              : DividedList(
                  children: [
                    for (final entry in entries)
                      ParkedVehicleTile(
                        entry: entry,
                        onTap: () => showCheckOutSheet(context, entry),
                      ),
                  ],
                ),
        ),
        if (entries.isNotEmpty) ...const [
          SizedBox(height: 12),
          Text(
            'Ketuk kendaraan untuk memproses keluar.',
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ],
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: StadiumBorder(
        side: selected ? BorderSide.none : const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}
