import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_theme.dart';
import '../l10n/app_strings.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    languageNotifier.addListener(_rebuild);
  }
  void _rebuild() => setState(() {});
  @override
  void dispose() {
    languageNotifier.removeListener(_rebuild);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final t = AppTheme.of(context);

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 16),

              // ── Avatar + Info ──
              _ProfileCard(s: s, t: t),

              const SizedBox(height: 16),

              // ── Stats ──
              Row(
                children: [
                  _ProfileStat(value: '34',     label: s.phonesSold),
                  const SizedBox(width: 12),
                  _ProfileStat(
                      value: '12 500', label: s.creditDzd,
                      accent: AppColors.cyan),
                ],
              ),

              const SizedBox(height: 16),

              // ── Info rows ──
              Container(
                decoration: BoxDecoration(
                    color: t.card, borderRadius: AppRadius.blg),
                child: Column(
                  children: [
                    _ProfileRow(icon: Icons.storefront_outlined,
                        label: s.boutique, value: s.sellerShop),
                    _Divider(isDark: t.isDark),
                    _ProfileRow(icon: Icons.phone_outlined,
                        label: s.phone, value: s.sellerPhoneValue),
                    _Divider(isDark: t.isDark),
                    _ProfileRow(icon: Icons.badge_outlined,
                        label: s.usernameField, value: s.sellerUsernameValue),
                    _Divider(isDark: t.isDark),
                    _ProfileRow(icon: Icons.calendar_today_outlined,
                        label: s.memberSince, value: s.memberSinceValue),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── Language Selector ──
              Container(
                decoration: BoxDecoration(
                    color: t.card, borderRadius: AppRadius.blg),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 12),
                      child: Row(
                        children: [
                          const Icon(Icons.language_rounded,
                              size: 16, color: AppColors.cyan),
                          const SizedBox(width: 8),
                          Text(s.language,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: t.fg)),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        _LangOption(
                          label: s.french, flag: '🇫🇷',
                          selected: languageNotifier.isFr,
                          onTap: languageNotifier.setFrench,
                        ),
                        const SizedBox(width: 10),
                        _LangOption(
                          label: s.arabic, flag: '🇩🇿',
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
                onTap: () => Navigator.of(context).pushAndRemoveUntil(
                  PageRouteBuilder(
                    pageBuilder: (_, a, __) => const LoginScreen(),
                    transitionsBuilder: (_, a, __, child) =>
                        FadeTransition(opacity: a, child: child),
                    transitionDuration: const Duration(milliseconds: 400),
                  ),
                  (_) => false,
                ),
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
                      Icon(Icons.logout_rounded, color: Colors.redAccent, size: 18),
                      SizedBox(width: 8),
                      Text('Se déconnecter',
                          style: TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w700, fontSize: 14)),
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

// ─── Profile Card ─────────────────────────────────────────────────────────────
class _ProfileCard extends StatelessWidget {
  final S s;
  final AppTheme t;
  const _ProfileCard({required this.s, required this.t});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: AppRadius.bxl,
        boxShadow: [t.cardShadow],
      ),
      child: Column(
        children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              color: AppColors.cyan.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(
                  color: AppColors.cyan.withOpacity(0.3), width: 2),
            ),
            child: const Center(
              child: Text('SN',
                  style: TextStyle(
                      color: AppColors.cyan, fontSize: 24,
                      fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(height: 14),
          Text(s.sellerDisplayName,
              style: GoogleFonts.dmSans(
                  fontSize: 20, fontWeight: FontWeight.w700, color: t.fg)),
          const SizedBox(height: 4),
          Text(s.sellerCity, style: TextStyle(fontSize: 13, color: t.sub)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.cyan.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(s.activeSeller,
                style: const TextStyle(
                    color: AppColors.cyan,
                    fontSize: 11, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// ─── Language Option ──────────────────────────────────────────────────────────
class _LangOption extends StatelessWidget {
  final String label, flag;
  final bool selected;
  final VoidCallback onTap;

  const _LangOption({
    required this.label, required this.flag,
    required this.selected, required this.onTap,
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
              Text(label,
                  style: TextStyle(
                    fontSize: 13,
                    color: selected ? color : Colors.grey,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  )),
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

// ─── Profile Stat ─────────────────────────────────────────────────────────────
class _ProfileStat extends StatelessWidget {
  final String value, label;
  final Color? accent;

  const _ProfileStat({required this.value, required this.label, this.accent});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(color: t.card, borderRadius: AppRadius.blg),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w800,
                    color: accent ?? t.fg, letterSpacing: -0.5)),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(fontSize: 12, color: t.sub),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ─── Profile Row ──────────────────────────────────────────────────────────────
class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String label, value;

  const _ProfileRow({required this.icon, required this.label, required this.value});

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
          Text(value,
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600, color: t.fg)),
        ],
      ),
    );
  }
}

// ─── Divider ──────────────────────────────────────────────────────────────────
class _Divider extends StatelessWidget {
  final bool isDark;
  const _Divider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1, indent: 52,
      color: isDark
          ? Colors.white.withOpacity(0.06)
          : Colors.black.withOpacity(0.06),
    );
  }
}