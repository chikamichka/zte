import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../l10n/app_strings.dart';
import '../../models/app_service.dart';
import '../../services/auth_service.dart';
import '../../app_services/zte_bonus/screens/home_screen.dart';
import '../../app_services/zte_bonus/screens/zte_register_screen.dart';
import '../../app_services/zte_bonus/screens/zte_pending_screen.dart';
import '../widgets/service_card.dart';

/// Tab 1 : Services picker.
/// Lets the user pick a subscribed service and routes them to the right
/// place depending on that service's activation status.
class ServicesTabScreen extends StatefulWidget {
  const ServicesTabScreen({super.key});
  @override
  State<ServicesTabScreen> createState() => _ServicesTabScreenState();
}

class _ServicesTabScreenState extends State<ServicesTabScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));
  late final Animation<double> _fade =
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  late final Animation<double> _slide = Tween<double>(begin: 40, end: 0)
      .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

  final _authService = AuthService();
  bool _navigating = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 150), _ctrl.forward);
    languageNotifier.addListener(_rebuild);
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    languageNotifier.removeListener(_rebuild);
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _openService(AppService service) async {
    if (!service.available || _navigating) return;

    switch (service.id) {
      case 'zte':
        await _openZte();
        break;
      default:
        break;
    }
  }

  /// Routes based on the user's ZTE service status:
  /// - not_activated -> registration form
  /// - pending        -> "waiting for admin approval" screen
  /// - approved       -> the actual ZTE PDV app (HomeScreen)
  Future<void> _openZte() async {
    setState(() => _navigating = true);

    final user = await _authService.getStoredUser();
    final zteStatus = user?.serviceStatus('ZTE');

    if (!mounted) return;
    setState(() => _navigating = false);

    Widget destination;
    if (zteStatus == null || zteStatus.isNotActivated) {
      destination = const ZteRegisterScreen();
    } else if (zteStatus.isPending) {
      destination = const ZtePendingScreen();
    } else {
      destination = const HomeScreen();
    }

    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, a, __) => destination,
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final s = S.of(context);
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
                  s.yourServices,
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
                  s.selectServiceSubtitle,
                  style: TextStyle(fontSize: 14, color: t.sub, height: 1.5),
                ),

                const SizedBox(height: 32),

                for (final service in kAvailableServices) ...[
                  ServiceCard(service: service, t: t, onTap: _openService),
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