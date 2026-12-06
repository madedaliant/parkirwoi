import 'package:flutter/material.dart';

import '../data/parking_scope.dart';
import '../models/parking_entry.dart';
import '../widgets/common.dart';
import 'check_out_sheet.dart';
import 'sheet_scaffold.dart';

/// Dari dashboard: pilih kendaraan yang keluar, lalu lanjut ke konfirmasi biaya.
Future<void> showExitPickerSheet(BuildContext context) async {
  final parking = ParkingScope.read(context);
  if (parking.parked.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Belum ada kendaraan yang sedang parkir.')),
    );
    return;
  }

  final entry = await showAppSheet<ParkingEntry>(
    context,
    (_) => const _ExitPickerSheet(),
  );
  if (entry != null && context.mounted) {
    await showCheckOutSheet(context, entry);
  }
}

class _ExitPickerSheet extends StatelessWidget {
  const _ExitPickerSheet();

  @override
  Widget build(BuildContext context) {
    final entries = ParkingScope.of(context).parked;

    return SheetScaffold(
      title: 'Pilih kendaraan keluar',
      child: AppCard(
        child: DividedList(
          children: [
            for (final entry in entries)
              ParkedVehicleTile(
                entry: entry,
                onTap: () => Navigator.of(context).pop(entry),
              ),
          ],
        ),
      ),
    );
  }
}
