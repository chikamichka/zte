import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../services/auth_service.dart';

/// Header card on the account screen: avatar initial, name and phone number.
class AccountHero extends StatelessWidget {
  final AppUser? user;
  final AppTheme t;
  const AccountHero({super.key, required this.user, required this.t});

  @override
  Widget build(BuildContext context) {
    final initial =
        (user?.name.isNotEmpty ?? false) ? user!.name[0].toUpperCase() : '?';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: AppRadius.blg,
        border: Border.all(color: t.borderColor, width: 0.8),
        boxShadow: [t.cardShadow],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.cyanGlow,
              borderRadius: AppRadius.bmd,
            ),
            child: Text(
              initial,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.cyan,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.name ?? '—',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: t.fg,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  user?.username ?? '',
                  style: TextStyle(fontSize: 12.5, color: t.sub),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}