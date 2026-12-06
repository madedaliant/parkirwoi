import 'package:flutter/material.dart';

import '../data/parking_scope.dart';
import '../models/daily_report.dart';
import '../models/vehicle_type.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/page_scaffold.dart';

/// Halaman 3: Laporan pendapatan harian.
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  DateTime? _selected; // null = hari ini

  DateTime _shift(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

  @override
  Widget build(BuildContext context) {
    final parking = ParkingScope.of(context);
    final today = parking.today;
    final date = _selected ?? today;
    final report = parking.reportFor(date);

    return PageScaffold(
      title: 'Laporan pendapatan',
      children: [
        _DateNavigator(
          date: date,
          canGoNext: date.isBefore(today),
          onPrevious: () => setState(() => _selected = _shift(date, -1)),
          onNext: () => setState(() => _selected = _shift(date, 1)),
        ),
        const SizedBox(height: 16),
        _TotalCard(report: report),
        const SizedBox(height: 28),
        const SectionTitle('Rincian per jenis'),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _TypeSummaryCard(type: VehicleType.mobil, summary: report.mobil),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _TypeSummaryCard(type: VehicleType.motor, summary: report.motor),
            ),
          ],
        ),
      ],
    );
  }
}

class _DateNavigator extends StatelessWidget {
  const _DateNavigator({
    required this.date,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime date;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 18,
      child: Row(
        children: [
          IconButton(
            onPressed: onPrevious,
            tooltip: 'Hari sebelumnya',
            color: AppColors.primary,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.calendar_today_outlined, size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    formatDateLong(date),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: canGoNext ? onNext : null,
            tooltip: 'Hari berikutnya',
            color: AppColors.primary,
            disabledColor: const Color(0xFFB4B8CC),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.report});

  final DailyReport report;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total pendapatan',
            style: TextStyle(
              color: Color(0xFFD9DAF7),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(report.totalRevenue),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.5,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${report.totalVehicles} kendaraan keluar',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class _TypeSummaryCard extends StatelessWidget {
  const _TypeSummaryCard({required this.type, required this.summary});

  final VehicleType type;
  final TypeSummary summary;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(type.icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                type.label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '${summary.count} kendaraan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(summary.revenue),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
