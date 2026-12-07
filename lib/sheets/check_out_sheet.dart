import 'package:flutter/material.dart';

import '../data/parking_storage_exception.dart';
import '../data/parking_scope.dart';
import '../models/parking_entry.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import 'sheet_scaffold.dart';

/// Ringkasan biaya + konfirmasi "Kendaraan keluar".
Future<void> showCheckOutSheet(BuildContext context, ParkingEntry entry) =>
    showAppSheet<void>(context, (_) => _CheckOutSheet(entry: entry));

class _CheckOutSheet extends StatefulWidget {
  const _CheckOutSheet({required this.entry});

  final ParkingEntry entry;

  @override
  State<_CheckOutSheet> createState() => _CheckOutSheetState();
}

class _CheckOutSheetState extends State<_CheckOutSheet> {
  // Waktu dikunci saat sheet dibuka agar biaya yang tampil = biaya yang dicatat.
  final DateTime _now = DateTime.now();
  String? _error;
  bool _saving = false;

  Future<void> _confirm() async {
    if (_saving) return;
    setState(() => _saving = true);
    final entry = widget.entry;
    try {
      final fee = await ParkingScope.read(context).checkOut(entry, at: _now);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text('${entry.plate} keluar · ${formatRupiah(fee)}')),
      );
    } on ParkingStorageException catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'parking database',
          context: ErrorDescription('while saving a vehicle exit'),
        ),
      );
      if (mounted) {
        setState(() => _error = 'Data gagal disimpan. Silakan coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;

    return SheetScaffold(
      title: 'Kendaraan keluar',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(
                icon: entry.type.icon,
                background: AppColors.primaryTint,
                color: AppColors.primary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.plate,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${entry.type.label} · Masuk ${formatTime(entry.entryTime)}',
                      style: AppText.rowSubtitle,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _InfoRow('Durasi', formatDuration(entry.durationAt(_now))),
                const SizedBox(height: 10),
                _InfoRow(
                  'Tarif',
                  '${formatRupiah(entry.type.hourlyRate)} jam pertama',
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(),
                ),
                _InfoRow('Total bayar', formatRupiah(entry.feeAt(_now)),
                    strong: true),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '10 menit pertama gratis. Setelahnya, tarif jam pertama berlaku '
            'hingga 1 jam; setiap jam berikutnya dikenai '
            '${formatRupiah(entry.type.additionalHourlyRate)}. '
            'Maksimal ${formatRupiah(entry.type.maxFee)} per sesi.',
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: const TextStyle(color: AppColors.danger),
            ),
          ],
          const SizedBox(height: 20),
          PrimaryButton(label: 'Konfirmasi keluar', onPressed: _confirm),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: strong ? 16 : 15,
            fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
            color: strong ? AppColors.ink : AppColors.muted,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: strong ? 22 : 15,
            fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}
