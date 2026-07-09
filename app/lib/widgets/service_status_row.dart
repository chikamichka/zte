import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../l10n/app_strings.dart';
import '../../models/app_service.dart';
import '../../services/auth_service.dart';

/// One row in the "My services" card on the account screen: shows the
/// service icon/name plus a colored pill for its current status.
class ServiceStatusRow extends StatelessWidget {
  final AppService service;
  final ServiceStatus? status;

  const ServiceStatusRow({super.key, required this.service, required this.status});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final s = S.of(context);

    final String label;
    final Color color;
    if (status == null || status!.isNotActivated) {
      label = s.statusNotActivated;
      color = t.sub;
    } else if (status!.isPending) {
      label = s.statusPending;
      color = Colors.orange.shade700;
    } else {
      label = s.statusActive;
      color = AppColors.green;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.cyan.withOpacity(0.1),
              borderRadius: AppRadius.bsm,
            ),
            child: Icon(service.icon, size: 15, color: AppColors.cyan),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              service.name,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: t.fg,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}