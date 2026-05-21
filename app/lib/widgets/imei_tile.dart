import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../l10n/app_strings.dart';
import '../models/imei_entry.dart';
import '../screens/imei_detail_screen.dart';

/// List tile representing a single [ImeiEntry].
/// Tapping opens [ImeiDetailScreen] when [onUpdate] is provided.
class ImeiTile extends StatelessWidget {
  final ImeiEntry data;
  final void Function(ImeiEntry updated)? onUpdate;

  const ImeiTile({
    super.key,
    required this.data,
    this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final s      = S.of(context);
    final t      = AppTheme.of(context);
    final status = data.status;
    final color  = StatusStyle.color(status);

    return GestureDetector(
      onTap: onUpdate == null
          ? null
          : () => ImeiDetailScreen.push(context, entry: data, onUpdate: onUpdate!),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: AppRadius.bmd,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
          ],
        ),
        child: Row(
          children: [
            // Status icon
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: AppRadius.bsm,
              ),
              child: Icon(StatusStyle.icon(status), color: color, size: 20),
            ),
            const SizedBox(width: 14),

            // Model + IMEI
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.model,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14, color: t.fg)),
                  const SizedBox(height: 3),
                  Text(data.imei,
                      style: TextStyle(
                          fontSize: 11, color: t.sub,
                          fontFamily: 'monospace', letterSpacing: 0.8)),
                ],
              ),
            ),

            // Status badge + bonus + date
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    s.statusLabel(status),
                    style: TextStyle(
                        color: color, fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 4),
                if (status == 'confirmed' && data.bonus != '0')
                  Text('+${data.bonus} DZD',
                      style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.green,
                          fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(s.formatMockDate(data.date),
                    style: TextStyle(fontSize: 10, color: t.sub)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}