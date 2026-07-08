import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/app_theme.dart';
import '../../../l10n/app_strings.dart';
import '../../../services/auth_service.dart';
import '../../../login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();

  PDVUser? _user;
  bool _loadingUser = true;

  // Both sourced live from Odoo — never computed locally:
  //  - phonesScanned : count of every IMEI this PDV has scanned (activated
  //    or not), via GET /pdv/imeis?statut=all.
  //  - bonusTotal    : bonus_total on zte.pdv (everything ever credited,
  //    unaffected by redemptions) via GET /pdv/balance. Deliberately NOT
  //    credit_balance (the spendable "solde" shown on home/redeem) — this
  //    stat is the lifetime total, matching the field's Odoo label.
  int _phonesScanned = 0;
  double _bonusTotal = 0;
  bool _loadingStats = true;
  bool _statsFailed = false;

  @override
  void initState() {
    super.initState();
    languageNotifier.addListener(_rebuild);
    _loadAll();
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    languageNotifier.removeListener(_rebuild);
    super.dispose();
  }

  Future<void> _loadAll() => Future.wait([_loadUser(), _loadStats()]);

  Future<void> _loadUser() async {
    final user = await _authService.getStoredUser();
    if (!mounted) return;
    setState(() {
      _user = user;
      _loadingUser = false;
    });
  }

  Future<void> _loadStats() async {
    setState(() { _loadingStats = true; _statsFailed = false; });
    try {
      final results = await Future.wait([
        _authService.getBalance(),
        _authService.getImeiStats(),
      ]);
      final balance = results[0] as PDVBalance;
      final stats   = results[1] as PDVImeiStats;
      if (!mounted) return;
      setState(() {
        _bonusTotal    = balance.earnedTotal;
        _phonesScanned = stats.count;
        _loadingStats  = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() { _loadingStats = false; _statsFailed = true; });
    }
  }

  Future<void> _handleLogout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (_, a, __) => const LoginScreen(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final t = AppTheme.of(context);

    if (_loadingUser) {
      return Scaffold(
        backgroundColor: t.bg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadAll,
          color: AppColors.cyan,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.navProfile,
                  style: GoogleFonts.dmSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: t.fg,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 18),

                _ProfileHero(user: _user, t: t),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                        icon: Icons.savings_rounded,
                        color: AppColors.cyan,
                        bgColor: AppColors.cyanGlow,
                        loading: _loadingStats,
                        value: _bonusTotal.toStringAsFixed(0),
                        suffix: 'DA',
                        label: 'Bonus Total (DA)',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatTile(
                        icon: Icons.phone_android_rounded,
                        color: AppColors.green,
                        bgColor: AppColors.greenBg,
                        loading: _loadingStats,
                        value: '$_phonesScanned',
                        suffix: null,
                        label: 'Téléphones scannés',
                      ),
                    ),
                  ],
                ),
                if (_statsFailed) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _loadStats,
                    child: Row(
                      children: [
                        Icon(Icons.error_outline_rounded,
                            size: 14, color: t.sub),
                        const SizedBox(width: 6),
                        Text(
                          'Statistiques indisponibles · réessayer',
                          style: TextStyle(fontSize: 11.5, color: t.sub),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 28),

                _SectionEyebrow(label: 'COMPTE', t: t),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: t.card,
                    borderRadius: AppRadius.blg,
                    border: Border.all(color: t.borderColor, width: 0.8),
                  ),
                  child: Column(
                    children: [
                      _ProfileRow(
                        icon: Icons.storefront_outlined,
                        label: s.boutique,
                        value: _user?.name ?? '—',
                      ),
                      _Divider(isDark: t.isDark),
                      _ProfileRow(
                        icon: Icons.mail_outline_rounded,
                        label: 'Email',
                        value: _user?.username ?? '—',
                      ),
                      _Divider(isDark: t.isDark),
                      _ProfileRow(
                        icon: Icons.location_on_outlined,
                        label: s.wilayaLabel,
                        value: _user?.wilaya ?? s.notSpecified,
                      ),
                      _Divider(isDark: t.isDark),
                      _ProfileRow(
                        icon: Icons.phone_outlined,
                        label: 'Téléphone',
                        value: (_user?.phone != null && _user!.phone!.isNotEmpty)
                            ? _user!.phone!
                            : s.notSpecified,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                _SectionEyebrow(label: 'PRÉFÉRENCES', t: t),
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
                            s.language,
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

                const SizedBox(height: 24),

                GestureDetector(
                  onTap: _handleLogout,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.08),
                      borderRadius: AppRadius.bmd,
                      border: Border.all(color: Colors.red.withOpacity(0.15)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout_rounded,
                            color: Colors.redAccent, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Se déconnecter',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Profile Hero ─────────────────────────────────────────────────────────────
/// Full-width identity card: avatar, name, wilaya, and an "active" pill.
/// Kept in the app's existing card/cyan language on purpose — this is one
/// screen inside an established product, so the redesign leans on stronger
/// hierarchy and spacing rather than a new palette.
class _ProfileHero extends StatelessWidget {
  final PDVUser? user;
  final AppTheme t;
  const _ProfileHero({required this.user, required this.t});

  String get _initials {
    final name = user?.name.trim() ?? '';
    if (name.isEmpty) return '?';
    final parts = name.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: AppRadius.bxl,
        border: Border.all(color: t.borderColor, width: 0.8),
        boxShadow: [t.cardShadow],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.cyan.withOpacity(0.22),
                  AppColors.cyan.withOpacity(0.06),
                ],
              ),
              border: Border.all(color: AppColors.cyan.withOpacity(0.35), width: 1.6),
            ),
            child: Center(
              child: Text(
                _initials,
                style: const TextStyle(
                  color: AppColors.cyan,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.name ?? 'Point de vente',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: t.fg,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.location_on_rounded, size: 13, color: t.sub),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        user?.wilaya ?? '—',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.5, color: t.sub),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.green.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6, height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Vendeur actif',
                        style: TextStyle(
                          color: AppColors.green,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stat Tile ────────────────────────────────────────────────────────────────
class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color color, bgColor;
  final bool loading;
  final String value;
  final String? suffix;
  final String label;

  const _StatTile({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.loading,
    required this.value,
    required this.suffix,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: AppRadius.blg,
        border: Border.all(color: t.borderColor, width: 0.8),
        boxShadow: [t.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(color: bgColor, borderRadius: AppRadius.bsm),
            child: Icon(icon, color: color, size: 17),
          ),
          const SizedBox(height: 12),
          if (loading)
            SizedBox(
              width: 16, height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: t.sub),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: t.fg,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                if (suffix != null) ...[
                  const SizedBox(width: 3),
                  Text(
                    suffix!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: t.sub,
                    ),
                  ),
                ],
              ],
            ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11.5, color: t.sub, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

// ─── Section Eyebrow ──────────────────────────────────────────────────────────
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

// ─── Profile Row ─────────────────────────────────────────────────────────────
class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String label, value;

  const _ProfileRow({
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
            width: 30, height: 30,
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

// ─── Divider ─────────────────────────────────────────────────────────────────
class _Divider extends StatelessWidget {
  final bool isDark;
  const _Divider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 58,
      color: isDark
          ? Colors.white.withOpacity(0.06)
          : Colors.black.withOpacity(0.06),
    );
  }
}