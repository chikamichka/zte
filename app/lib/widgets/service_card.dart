import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../l10n/app_strings.dart';
import '../../models/app_service.dart';

/// One tappable card in the "Your services" picker list.
class ServiceCard extends StatelessWidget {
  final AppService service;
  final AppTheme t;
  final ValueChanged<AppService> onTap;

  const ServiceCard({
    super.key,
    required this.service,
    required this.t,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final disabled = !service.available;

    return GestureDetector(
      onTap: () => onTap(service),
      child: Opacity(
        opacity: disabled ? 0.5 : 1,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: AppRadius.bxl,
            border: Border.all(color: t.borderColor, width: 0.8),
            boxShadow: disabled
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(t.isDark ? 0.35 : 0.05),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.cyanGlow,
                  borderRadius: AppRadius.bmd,
                ),
                child: Icon(service.icon, color: AppColors.cyan, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: t.fg,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      disabled ? s.comingSoon : service.description,
                      style: TextStyle(fontSize: 12.5, color: t.sub, height: 1.4),
                    ),
                  ],
                ),
              ),
              Icon(
                disabled
                    ? Icons.lock_outline_rounded
                    : Icons.arrow_forward_ios_rounded,
                size: disabled ? 18 : 15,
                color: t.sub,
              ),
            ],
          ),
        ),
      ),
    );
  }
}