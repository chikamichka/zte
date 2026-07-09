import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'l10n/app_strings.dart';
import 'models/app_service.dart';
import 'services/auth_service.dart';
import 'login_screen.dart';
import 'app_services/zte_bonus/screens/home_screen.dart';
import 'app_services/zte_bonus/screens/zte_register_screen.dart';
import 'app_services/zte_bonus/screens/zte_pending_screen.dart';

// ─── Root Shell ─────────────────────────────────────────────────────────────
/// Entry point after login. Hosts the bottom nav with 3 tabs:
/// Services (picker) / Tableau de bord (placeholder for now) / Compte.
class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});
  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  int _currentIndex = 0;

  static const List<Widget> _tabs = [
    _ServicesTab(),
    _DashboardTab(),
    _AccountTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: _MainNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        t: t,
      ),
    );
  }
}

// ─── Bottom Nav Bar ─────────────────────────────────────────────────────────
class _MainNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final AppTheme t;

  const _MainNavBar({
    required this.currentIndex,
    required this.onTap,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, _, __) {
        final s = S.of(context);
        return Container(
          decoration: BoxDecoration(
            color: t.surface,
            border: Border(top: BorderSide(color: t.borderColor, width: 0.8)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: _NavItem(
                      icon: Icons.grid_view_outlined,
                      activeIcon: Icons.grid_view_rounded,
                      label: s.navServices,
                      selected: currentIndex == 0,
                      onTap: () => onTap(0),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.space_dashboard_outlined,
                      activeIcon: Icons.space_dashboard_rounded,
                      label: s.navDashboard,
                      selected: currentIndex == 1,
                      onTap: () => onTap(1),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.person_outline_rounded,
                      activeIcon: Icons.person_rounded,
                      label: s.navAccount,
                      selected: currentIndex == 2,
                      onTap: () => onTap(2),
                    ),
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

class _NavItem extends StatelessWidget {
  final IconData icon, activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.cyanGlow : Colors.transparent,
          borderRadius: AppRadius.bmd,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? activeIcon : icon,
              size: 22,
              color: selected ? AppColors.cyan : t.sub,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.cyan : t.sub,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Tab 1 : Services picker ────────────────────────────────────────────────
class _ServicesTab extends StatefulWidget {
  const _ServicesTab();
  @override
  State<_ServicesTab> createState() => _ServicesTabState();
}

class _ServicesTabState extends State<_ServicesTab>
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
              if (!disabled)
                Icon(Icons.arrow_forward_ios_rounded, size: 15, color: t.sub),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Tab 2 : Dashboard (placeholder) ────────────────────────────────────────
class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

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

// ─── Tab 3 : Account ────────────────────────────────────────────────────────
/// Global-account info (from /auth/*, not the PDV-specific profile) plus the
/// status of every service the user could subscribe to.
class _AccountTab extends StatefulWidget {
  const _AccountTab();
  @override
  State<_AccountTab> createState() => _AccountTabState();
}

class _AccountTabState extends State<_AccountTab> {
  final _authService = AuthService();

  AppUser? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    languageNotifier.addListener(_rebuild);
    _loadUser();
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    languageNotifier.removeListener(_rebuild);
    super.dispose();
  }

  Future<void> _loadUser() async {
    // Try a live refresh first (also picks up admin approvals), fall back
    // to the cached copy if the network call fails.
    setState(() => _loading = true);
    try {
      final user = await _authService.refreshProfile();
      if (!mounted) return;
      setState(() { _user = user; _loading = false; });
    } catch (_) {
      final cached = await _authService.getStoredUser();
      if (!mounted) return;
      setState(() { _user = cached; _loading = false; });
    }
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final s = S.of(context);

    if (_loading && _user == null) {
      return Scaffold(
        backgroundColor: t.bg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadUser,
          color: AppColors.cyan,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.myAccount,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: t.fg,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 18),

                _AccountHero(user: _user, t: t),

                const SizedBox(height: 28),

                _SectionEyebrow(label: s.informationsSection, t: t),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: t.card,
                    borderRadius: AppRadius.blg,
                    border: Border.all(color: t.borderColor, width: 0.8),
                  ),
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.person_outline_rounded,
                        label: s.nameLabel,
                        value: _user?.name ?? '—',
                      ),
                      _RowDivider(isDark: t.isDark),
                      _InfoRow(
                        icon: Icons.phone_outlined,
                        label: s.phone,
                        value: _user?.username ?? '—',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                _SectionEyebrow(label: s.myServicesSection, t: t),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: t.card,
                    borderRadius: AppRadius.blg,
                    border: Border.all(color: t.borderColor, width: 0.8),
                  ),
                  child: Column(
                    children: [
                      for (int i = 0; i < kAvailableServices.length; i++) ...[
                        if (i > 0) _RowDivider(isDark: t.isDark),
                        _ServiceStatusRow(
                          service: kAvailableServices[i],
                          status: _user?.serviceStatus(
                              kAvailableServices[i].id.toUpperCase()),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                _SectionEyebrow(label: s.preferencesSection, t: t),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: t.card,
                    borderRadius: AppRadius.blg,
                    border: Border.all(color: t.borderColor, width: 0.8),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.language_rounded,
                              size: 16, color: AppColors.cyan),
                          const SizedBox(width: 8),
                          Text(
                            s.languageLabel,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: t.fg,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _LangOption(
                            label: s.french,
                            flag: '🇫🇷',
                            selected: languageNotifier.isFr,
                            onTap: languageNotifier.setFrench,
                          ),
                          const SizedBox(width: 10),
                          _LangOption(
                            label: s.arabic,
                            flag: '🇩🇿',
                            selected: languageNotifier.isAr,
                            onTap: languageNotifier.setArabic,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: Text(s.logoutButton),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent, width: 0.8),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: AppRadius.bmd),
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

// ─── Account Hero ────────────────────────────────────────────────────────────
class _AccountHero extends StatelessWidget {
  final AppUser? user;
  final AppTheme t;
  const _AccountHero({required this.user, required this.t});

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

// ─── Service Status Row ─────────────────────────────────────────────────────
class _ServiceStatusRow extends StatelessWidget {
  final AppService service;
  final ServiceStatus? status;

  const _ServiceStatusRow({required this.service, required this.status});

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

// ─── Language Option ─────────────────────────────────────────────────────────
class _LangOption extends StatelessWidget {
  final String label, flag;
  final bool selected;
  final VoidCallback onTap;

  const _LangOption({
    required this.label,
    required this.flag,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F7FA);
    const color = AppColors.cyan;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.1) : fill,
            borderRadius: AppRadius.bsm,
            border: Border.all(
              color: selected ? color : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(flag, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: selected ? color : Colors.grey,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 6),
                const Icon(Icons.check_circle_rounded, color: color, size: 14),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Shared small pieces ─────────────────────────────────────────────────────
class _SectionEyebrow extends StatelessWidget {
  final String label;
  final AppTheme t;
  const _SectionEyebrow({required this.label, required this.t});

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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;

  const _InfoRow({required this.icon, required this.label, required this.value});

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

class _RowDivider extends StatelessWidget {
  final bool isDark;
  const _RowDivider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 58,
      color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06),
    );
  }
}