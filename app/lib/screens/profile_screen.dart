import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
    languageNotifier.addListener(_onLang);
  }

  void _onLang() => setState(() {});

  @override
  void dispose() {
    languageNotifier.removeListener(_onLang);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const cyan = Color(0xFF00AEEF);
    final bg = isDark ? const Color(0xFF111111) : const Color(0xFFF5F7FA);
    final card = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final fg = isDark ? Colors.white : const Color(0xFF1A1A2E);
    final sub = isDark ? Colors.grey[500]! : Colors.grey[500]!;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 16),

              // ── Avatar + Info ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: isDark
                      ? []
                      : [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 20)
                        ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: cyan.withOpacity(0.12),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: cyan.withOpacity(0.3), width: 2),
                      ),
                      child: const Center(
                        child: Text('SN',
                            style: TextStyle(
                                color: cyan,
                                fontSize: 24,
                                fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(s.sellerDisplayName,
                        style: GoogleFonts.dmSans(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: fg)),
                    const SizedBox(height: 4),
                    Text(s.sellerCity,
                        style: TextStyle(fontSize: 13, color: sub)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: cyan.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(s.activeSeller,
                          style: const TextStyle(
                              color: cyan,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── Stats ──
              Row(
                children: [
                  _ProfileStat(
                      value: '34',
                      label: s.phonesSold,
                      card: card,
                      fg: fg,
                      sub: sub),
                  const SizedBox(width: 12),
                  _ProfileStat(
                      value: '12 500',
                      label: s.creditDzd,
                      card: card,
                      fg: fg,
                      sub: sub,
                      accent: cyan),
                ],
              ),

              const SizedBox(height: 16),

              // ── Info rows ──
              Container(
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    _ProfileRow(
                        icon: Icons.storefront_outlined,
                        label: s.boutique,
                        value: s.sellerShop,
                        fg: fg,
                        sub: sub),
                    _Divider(isDark: isDark),
                    _ProfileRow(
                        icon: Icons.phone_outlined,
                        label: s.phone,
                        value: s.sellerPhoneValue,
                        fg: fg,
                        sub: sub),
                    _Divider(isDark: isDark),
                    _ProfileRow(
                        icon: Icons.badge_outlined,
                        label: s.usernameField,
                        value: s.sellerUsernameValue,
                        fg: fg,
                        sub: sub),
                    _Divider(isDark: isDark),
                    _ProfileRow(
                        icon: Icons.calendar_today_outlined,
                        label: s.memberSince,
                        value: s.memberSinceValue,
                        fg: fg,
                        sub: sub),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── Language Selector ──
              Container(
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 12),
                      child: Row(
                        children: [
                          const Icon(Icons.language_rounded,
                              size: 16, color: cyan),
                          const SizedBox(width: 8),
                          Text(s.language,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: fg)),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        _LangOption(
                          label: s.french,
                          flag: '🇫🇷',
                          selected: languageNotifier.isFr,
                          onTap: () => languageNotifier.setFrench(),
                          color: cyan,
                        ),
                        const SizedBox(width: 10),
                        _LangOption(
                          label: s.arabic,
                          flag: '🇩🇿',
                          selected: languageNotifier.isAr,
                          onTap: () => languageNotifier.setArabic(),
                          color: cyan,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── Sign out ──
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    PageRouteBuilder(
                      pageBuilder: (_, a, __) => const LoginScreen(),
                      transitionsBuilder: (_, a, __, child) =>
                          FadeTransition(opacity: a, child: child),
                      transitionDuration: const Duration(milliseconds: 400),
                    ),
                    (_) => false,
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: Colors.red.withOpacity(0.15)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.logout_rounded,
                          color: Colors.redAccent, size: 18),
                      const SizedBox(width: 8),
                      Text(s.signOut,
                          style: const TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w700,
                              fontSize: 14)),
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

// ─── Language Option ──────────────────────────────────────────────────────────
class _LangOption extends StatelessWidget {
  final String label, flag;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  const _LangOption({
    required this.label,
    required this.flag,
    required this.selected,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F7FA);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.1) : fill,
            borderRadius: BorderRadius.circular(12),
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
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 6),
                Icon(Icons.check_circle_rounded, color: color, size: 14),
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
  final Color card, fg, sub;
  final Color? accent;

  const _ProfileStat({
    required this.value,
    required this.label,
    required this.card,
    required this.fg,
    required this.sub,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
            color: card, borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: accent ?? fg,
                    letterSpacing: -0.5)),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(fontSize: 12, color: sub),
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
  final Color fg, sub;

  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.fg,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF00AEEF)),
          const SizedBox(width: 14),
          Text(label, style: TextStyle(fontSize: 13, color: sub)),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: fg)),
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
      height: 1,
      indent: 52,
      color: isDark
          ? Colors.white.withOpacity(0.06)
          : Colors.black.withOpacity(0.06),
    );
  }
}