import 'package:flutter/material.dart';

import '../data/parking_scope.dart';
import '../models/parking_activity.dart';
import '../sheets/check_in_sheet.dart';
import '../sheets/exit_picker_sheet.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/occupancy_card.dart';
import '../widgets/page_scaffold.dart';

/// Halaman 1: Dashboard.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final parking = ParkingScope.of(context);
    final activities = parking.recentActivities();

    return PageScaffold(
      title: 'Dashboard',
      children: [
        OccupancyCard(parking: parking),
        const SizedBox(height: 28),
        const SectionTitle('Aksi cepat'),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _QuickAction(
                label: 'Kendaraan masuk',
                icon: Icons.login_rounded,
                filled: true,
                onTap: () => showCheckInSheet(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAction(
                label: 'Kendaraan keluar',
                icon: Icons.logout_rounded,
                onTap: () => showExitPickerSheet(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SectionTitle('Aktivitas terbaru'),
            Icon(Icons.access_time_rounded, color: AppColors.muted, size: 22),
          ],
        ),
        const SizedBox(height: 14),
        AppCard(
          child: activities.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Belum ada aktivitas. Catat kendaraan masuk untuk memulai.',
                    style: AppText.rowSubtitle,
                  ),
                )
              : DividedList(
                  children: [
                    for (final a in activities) _ActivityTile(activity: a),
                  ],
                ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? AppColors.primary : AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: filled ? BorderSide.none : const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: filled ? Colors.white : AppColors.primary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: filled ? Colors.white : AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity});

  final ParkingActivity activity;

  @override
  Widget build(BuildContext context) {
    final isEntry = activity.kind == ActivityKind.masuk;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          IconBadge(
            icon: isEntry ? Icons.login_rounded : Icons.logout_rounded,
            background: isEntry ? AppColors.successTint : AppColors.primaryTint,
            color: isEntry ? AppColors.success : AppColors.primary,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activity.plate, style: AppText.rowTitle),
                const SizedBox(height: 2),
                Text(
                  '${activity.type.label} · ${formatTime(activity.time)}',
                  style: AppText.rowSubtitle,
                ),
              ],
            ),
          ),
          Text(
            isEntry ? 'Masuk' : 'Keluar',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isEntry ? AppColors.success : AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
