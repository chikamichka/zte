import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'models/app_service.dart';
import 'app_services/zte_bonus/screens/home_screen.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});
  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));
  late final Animation<double> _fade =
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  late final Animation<double> _slide = Tween<double>(begin: 40, end: 0)
      .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 150), _ctrl.forward);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _openService(AppService service) {
    if (!service.available) return;

    switch (service.id) {
      case 'zte':
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (_, a, __) => const HomeScreen(),
            transitionsBuilder: (_, a, __, child) =>
                FadeTransition(opacity: a, child: child),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t  = AppTheme.of(context);
    final bg = t.isDark ? const Color(0xFF080808) : const Color(0xFFF4F7FB);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (_, child) => Opacity(
              opacity: _fade.value,
              child: Transform.translate(
                  offset: Offset(0, _slide.value), child: child),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),

                Image.asset('assets/images/ZTE-logo.png', width: 64),
                const SizedBox(height: 32),

                Text(
                  'Vos services',
                  style: TextStyle(
                    fontSize: 32,
                    height: 1.1,
                    color: t.fg,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sélectionnez un service pour continuer.',
                  style: TextStyle(fontSize: 14, color: t.sub, height: 1.5),
                ),

                const SizedBox(height: 32),

                for (final service in kAvailableServices) ...[
                  _ServiceCard(service: service, t: t, onTap: _openService),
                  const SizedBox(height: 14),
                ],

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final AppService service;
  final AppTheme t;
  final ValueChanged<AppService> onTap;

  const _ServiceCard({
    required this.service,
    required this.t,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
                      disabled ? 'Bientôt disponible' : service.description,
                      style: TextStyle(fontSize: 12.5, color: t.sub, height: 1.4),
                    ),
                  ],
                ),
              ),
              if (!disabled)
                Icon(Icons.arrow_forward_ios_rounded, size: 15, color: t.sub),
            ],
          ),
        ),
      ),
    );
  }
}