import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../l10n/app_strings.dart';
import '../../models/app_service.dart';
import '../../services/auth_service.dart';
import '../../login_screen.dart';
import '../widgets/account_hero.dart';
import '../widgets/service_status_row.dart';
import '../widgets/lang_option.dart';
import '../widgets/shared_rows.dart';

/// Tab 3 : Account.
/// Global-account info (from /auth/*, not the PDV-specific profile) plus the
/// status of every service the user could subscribe to.
class AccountTabScreen extends StatefulWidget {
  const AccountTabScreen({super.key});
  @override
  State<AccountTabScreen> createState() => _AccountTabScreenState();
}

class _AccountTabScreenState extends State<AccountTabScreen> {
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

                AccountHero(user: _user, t: t),

                const SizedBox(height: 28),

                SectionEyebrow(label: s.informationsSection, t: t),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: t.card,
                    borderRadius: AppRadius.blg,
                    border: Border.all(color: t.borderColor, width: 0.8),
                  ),
                  child: Column(
                    children: [
                      AppInfoRow(
                        icon: Icons.person_outline_rounded,
                        label: s.nameLabel,
                        value: _user?.name ?? '—',
                      ),
                      RowDivider(isDark: t.isDark),
                      AppInfoRow(
                        icon: Icons.phone_outlined,
                        label: s.phone,
                        value: _user?.username ?? '—',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                SectionEyebrow(label: s.myServicesSection, t: t),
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
                        if (i > 0) RowDivider(isDark: t.isDark),
                        ServiceStatusRow(
                          service: kAvailableServices[i],
                          status: _user?.serviceStatus(
                              kAvailableServices[i].id.toUpperCase()),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                SectionEyebrow(label: s.preferencesSection, t: t),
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
                          LangOption(
                            label: s.french,
                            flag: '🇫🇷',
                            selected: languageNotifier.isFr,
                            onTap: languageNotifier.setFrench,
                          ),
                          const SizedBox(width: 10),
                          LangOption(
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