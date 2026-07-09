import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../l10n/app_strings.dart';

/// Tab 2 : Dashboard (placeholder for now).
class DashboardTabScreen extends StatelessWidget {
  const DashboardTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);

    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, _, __) {
        final s = S.of(context);
        return Scaffold(
          backgroundColor: t.bg,
          body: SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.cyanGlow,
                      borderRadius: AppRadius.bmd,
                    ),
                    child: const Icon(Icons.space_dashboard_outlined,
                        size: 28, color: AppColors.cyan),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.dashboardTitle,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: t.fg,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.comingSoon,
                    style: TextStyle(fontSize: 13, color: t.sub),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}