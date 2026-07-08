import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_theme.dart';
import '../l10n/app_strings.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();

  PDVUser? _user;
  bool _loadingUser = true;

  int _phonesSold = 0;
  double _totalBonus = 0;
  bool _loadingStats = true;

  @override
  void initState() {
    super.initState();
    languageNotifier.addListener(_rebuild);
    _loadUser();
    _loadStats();
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    languageNotifier.removeListener(_rebuild);
    super.dispose();
  }

  Future<void> _loadUser() async {
    final user = await _authService.getStoredUser();
    if (!mounted) return;
    setState(() {
      _user = user;
      _loadingUser = false;
    });
  }

  Future<void> _loadStats() async {
    try {
      final stats = await _authService.getImeiStats();
      if (!mounted) return;
      setState(() {
        _phonesSold = stats.count;
        _totalBonus = stats.totalBonus;
        _loadingStats = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingStats = false);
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 16),

              // ── Top Side Side-by-Side Layout ──
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Côté Gauche: Carte de Profil
                  Expanded(
                    flex: 11,
                    child: _ProfileCard(user: _user, t: t),
                  ),
                  const SizedBox(width: 12),
                  
                  // Côté Droit: Statistiques empilées verticalement
                  Expanded(
                    flex: 9,
                    child: Column(
                      children: [
                        _ProfileStat(
                          value: _loadingStats ? '—' : '$_phonesSold',
                          label: s.phonesSold,
                        ),
                        const SizedBox(width: 0, height: 12), // Espace entre les deux stats
                        _ProfileStat(
                          value: _loadingStats ? '—' : _totalBonus.toStringAsFixed(0),
                          label: s.creditDzd,
                          accent: AppColors.cyan,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Informations du compte (Liste des champs)
              Container(
                decoration: BoxDecoration(
                  color: t.card,
                  borderRadius: AppRadius.blg,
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

              const SizedBox(height: 16),

              // ── Language Selector ──
              Container(
                decoration: BoxDecoration(
                  color: t.card,
                  borderRadius: AppRadius.blg,
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.language_rounded,
                            size: 16,
                            color: AppColors.cyan,
                          ),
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
                    ),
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

              const SizedBox(height: 16),

              // ── Sign out ──
              GestureDetector(
                onTap: _handleLogout,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.08),
                    borderRadius: AppRadius.bmd,
                    border: Border.all(color: Colors.red.withOpacity(0.15)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        color: Colors.redAccent,
                        size: 18,
                      ),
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

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Profile Card (Ajusté pour le côté gauche) ───────────────────────────────
class _ProfileCard extends StatelessWidget {
  final PDVUser? user;
  final AppTheme t;
  const _ProfileCard({required this.user, required this.t});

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
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: AppRadius.bxl,
        boxShadow: [t.cardShadow],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.cyan.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.cyan.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                _initials,
                style: const TextStyle(
                  color: AppColors.cyan,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user?.name ?? 'Point de vente',
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.dmSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: t.fg,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            user?.wilaya ?? '—',
            style: TextStyle(fontSize: 12, color: t.sub),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.cyan.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Vendeur actif',
              style: TextStyle(
                color: AppColors.cyan,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Profile Stat (Rendu réutilisable sans Expanded forcé) ───────────────────
class _ProfileStat extends StatelessWidget {
  final String value, label;
  final Color? accent;

  const _ProfileStat({required this.value, required this.label, this.accent});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      decoration: BoxDecoration(
        color: t.card, 
        borderRadius: AppRadius.blg,
        boxShadow: [t.cardShadow],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: accent ?? t.fg,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: t.sub),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.cyan),
          const SizedBox(width: 14),
          Text(label, style: TextStyle(fontSize: 13, color: t.sub)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: t.fg,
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
      indent: 52,
      color: isDark
          ? Colors.white.withOpacity(0.06)
          : Colors.black.withOpacity(0.06),
    );
  }
}
