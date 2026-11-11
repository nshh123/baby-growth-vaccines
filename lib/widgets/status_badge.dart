import 'package:flutter/material.dart';
import '../models/vaccine_model.dart';
import '../core/theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final VaccineStatus status;
  final bool compact;

  const StatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;
    IconData icon;

    switch (status) {
      case VaccineStatus.done:
        bg = AppColors.doneSoft;
        fg = AppColors.doneGreen;
        label = 'DONE';
        icon = Icons.check_circle_rounded;
        break;
      case VaccineStatus.dueSoon:
        bg = AppColors.dueSoonSoft;
        fg = AppColors.dueSoonAmber;
        label = 'DUE SOON';
        icon = Icons.access_time_filled_rounded;
        break;
      case VaccineStatus.late:
        bg = AppColors.lateSoft;
        fg = AppColors.lateRed;
        label = 'OVERDUE';
        icon = Icons.warning_rounded;
        break;
      case VaccineStatus.pending:
        bg = AppColors.pendingSoft;
        fg = AppColors.pendingGray;
        label = 'PENDING';
        icon = Icons.schedule_rounded;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 12 : 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
