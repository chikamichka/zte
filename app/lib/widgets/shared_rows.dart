import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

/// Small uppercase label used above a card/section (e.g. "INFORMATIONS").
class SectionEyebrow extends StatelessWidget {
  final String label;
  final AppTheme t;
  const SectionEyebrow({super.key, required this.label, required this.t});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
          color: t.sub,
        ),
      ),
    );
  }
}

/// A single "icon + label + value" row, used inside info/settings cards.
class AppInfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;

  const AppInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.cyan.withOpacity(0.1),
              borderRadius: AppRadius.bsm,
            ),
            child: Icon(icon, size: 15, color: AppColors.cyan),
          ),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(fontSize: 13, color: t.sub)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: t.fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Thin inset divider used between rows inside a card.
class RowDivider extends StatelessWidget {
  final bool isDark;
  const RowDivider({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 58,
      color:
          isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06),
    );
  }
}