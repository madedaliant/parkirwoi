import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/parking_controller.dart';
import '../data/parking_scope.dart';
import '../data/parking_storage_exception.dart';
import '../models/vehicle_type.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import 'sheet_scaffold.dart';

/// Form "Kendaraan masuk".
Future<void> showCheckInSheet(BuildContext context) =>
    showAppSheet<void>(context, (_) => const _CheckInSheet());

OutlineInputBorder _fieldBorder(Color color, [double width = 1]) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );

class _CheckInSheet extends StatefulWidget {
  const _CheckInSheet();

  @override
  State<_CheckInSheet> createState() => _CheckInSheetState();
}

class _CheckInSheetState extends State<_CheckInSheet> {
  final _plateController = TextEditingController();
  VehicleType _type = VehicleType.mobil;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _plateController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _saving = true);
    final parking = ParkingScope.read(context);
    try {
      final error = await parking.checkIn(_plateController.text, _type);
      if (!mounted) return;
      if (error != null) {
        setState(() => _error = error);
        return;
      }

      final plate = ParkingController.normalizePlate(_plateController.text) ??
          _plateController.text;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text('$plate masuk · ${_type.label}')),
      );
    } on ParkingStorageException catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'parking database',
          context: ErrorDescription('while saving a vehicle entry'),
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
    final parking = ParkingScope.of(context);

    return SheetScaffold(
      title: 'Kendaraan masuk',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Nomor plat', style: AppText.fieldLabel),
          const SizedBox(height: 8),
          TextField(
            controller: _plateController,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9 ]')),
              LengthLimitingTextInputFormatter(11),
            ],
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: 'DK 2763 CK',
              errorText: _error,
              filled: true,
              fillColor: AppColors.background,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              border: _fieldBorder(AppColors.border),
              enabledBorder: _fieldBorder(AppColors.border),
              focusedBorder: _fieldBorder(AppColors.primary, 1.5),
              errorBorder: _fieldBorder(AppColors.danger),
              focusedErrorBorder: _fieldBorder(AppColors.danger, 1.5),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Jenis kendaraan', style: AppText.fieldLabel),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final type in VehicleType.values) ...[
                if (type != VehicleType.values.first) const SizedBox(width: 10),
                Expanded(
                  child: _TypeOption(
                    type: type,
                    selected: _type == type,
                    available: parking.available(type),
                    onTap: () => setState(() {
                      _type = type;
                      _error = null;
                    }),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            '10 menit pertama gratis. Tarif berikutnya dihitung sesuai durasi '
            'parkir; batas maksimal berlaku per sesi.',
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Simpan', onPressed: _submit),
        ],
      ),
    );
  }
}

class _TypeOption extends StatelessWidget {
  const _TypeOption({
    required this.type,
    required this.selected,
    required this.available,
    required this.onTap,
  });

  final VehicleType type;
  final bool selected;
  final int available;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryTint : AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(type.icon, size: 22, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(type.label, style: AppText.rowTitle),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${formatRupiah(type.hourlyRate)} jam pertama',
                style: AppText.rowSubtitle.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 2),
              Text(
                '${formatRupiah(type.additionalHourlyRate)} / jam berikutnya',
                style: AppText.rowSubtitle.copyWith(fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                'Maks. ${formatRupiah(type.maxFee)} / sesi',
                style: AppText.rowSubtitle.copyWith(fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                available > 0 ? 'Sisa $available slot' : 'Penuh',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: available > 0 ? AppColors.success : AppColors.danger,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
