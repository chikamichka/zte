import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../../../l10n/app_strings.dart';
import '../models/imei_entry.dart';
import '../screens/imei_detail_screen.dart';

/// List tile representing a single [ImeiEntry].
/// Design: deep-surface card with a cyan/status left-accent line,
/// monospaced IMEI, status pill, and optional bonus amount.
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
    final bgColor= StatusStyle.bgColor(status);

    return GestureDetector(
      onTap: onUpdate == null
          ? null
          : () => ImeiDetailScreen.push(context, entry: data, onUpdate: onUpdate!),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: AppRadius.bmd,
          border: Border.all(color: t.borderColor, width: 0.8),
          boxShadow: [t.cardShadow],
        ),
        child: ClipRRect(
          borderRadius: AppRadius.bmd,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Left accent stripe ─────────────────────────────────────
                Container(width: 3.5, color: color),

                // ── Tile content ───────────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 13),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Status icon bubble
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: AppRadius.bsm,
                          ),
                          child: Icon(
                            StatusStyle.icon(status),
                            color: color,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 13),

                        // Model + IMEI
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                data.model,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: t.fg,
                                  letterSpacing: -0.1,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                data.imei,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: t.sub,
                                  fontFamily: 'monospace',
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 10),

                        // Right: status pill + bonus + date
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Status pill
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: bgColor,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                s.statusLabel(status),
                                style: TextStyle(
                                  color: color,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),

                            // Bonus: green + "+" when confirmed (earned),
                            // amber + clock when still pending (potential —
                            // not yet credited to zte.pdv.bonus_total until
                            // the admin activates the IMEI in Odoo).
                            if (data.bonus != '0') ...[
                              const SizedBox(height: 5),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    status == 'confirmed'
                                        ? Icons.add_rounded
                                        : Icons.schedule_rounded,
                                    size: 11,
                                    color: status == 'confirmed'
                                        ? AppColors.green
                                        : AppColors.amber,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${data.bonus} DZD',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: status == 'confirmed'
                                          ? AppColors.green
                                          : AppColors.amber,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],

                            const SizedBox(height: 4),
                            Text(
                              s.formatMockDate(data.date),
                              style: TextStyle(fontSize: 10, color: t.sub),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}