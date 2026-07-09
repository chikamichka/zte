import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/app_theme.dart';
import 'l10n/app_strings.dart';
import 'widgets/app_widgets.dart';
import 'services/auth_service.dart';
import 'screens/main_shell_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure  = true;
  bool _loading  = false;
  String? _error;

  final _authService = AuthService();

  late final AnimationController _formCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));
  late final Animation<double> _formSlide =
      Tween<double>(begin: 40, end: 0).animate(
          CurvedAnimation(parent: _formCtrl, curve: Curves.easeOutCubic));
  late final Animation<double> _formFade =
      CurvedAnimation(parent: _formCtrl, curve: Curves.easeOut);

  @override
  void initState() {
    super.initState();
    languageNotifier.addListener(_onLang);
    Future.delayed(const Duration(milliseconds: 200), _formCtrl.forward);
  }

  void _onLang() => setState(() {});

  @override
  void dispose() {
    languageNotifier.removeListener(_onLang);
    _formCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final s = S.of(context);
    FocusScope.of(context).unfocus();

    if (_userCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = s.fillAllFields);
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      await _authService.login(
        username: _userCtrl.text.trim(),
        password: _passCtrl.text,
      );

      if (!mounted) return;
      setState(() => _loading = false);

      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, a, __) => const MainShellScreen(),
          transitionsBuilder: (_, a, __, child) =>
              FadeTransition(opacity: a, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error   = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s      = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const cyan   = AppColors.cyan;
    final bg     = isDark ? const Color(0xFF080808) : const Color(0xFFF4F7FB);
    final cardBg = isDark ? const Color(0xFF111111) : Colors.white;
    final fg     = isDark ? Colors.white : const Color(0xFF0D0D0D);
    final sub    = isDark ? const Color(0xFF555555) : const Color(0xFFAAAAAA);
    final isAr   = languageNotifier.isAr;

    return Scaffold(
      backgroundColor: bg,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: AnimatedBuilder(
                animation: _formCtrl,
                builder: (_, child) => Opacity(
                  opacity: _formFade.value,
                  child: Transform.translate(
                      offset: Offset(0, _formSlide.value), child: child),
                ),
                child: Column(
                  crossAxisAlignment: isAr
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 60),

                    // Logo
                    Align(
                      alignment: isAr
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Image.asset('assets/images/ZTE-logo.png',
                          width: 72),
                    ),
                    const SizedBox(height: 40),

                    // Headline
                    Text(
                      'Bon retour.',
                      textAlign: isAr ? TextAlign.right : TextAlign.left,
                      style: isAr
                          ? TextStyle(
                              fontSize: 38, height: 1.2,
                              color: fg, fontWeight: FontWeight.w800)
                          : TextStyle(
                              fontSize: 40, height: 1.1,
                              color: fg, fontWeight: FontWeight.w700,
                              letterSpacing: -1.0),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.signInSubtitle,
                      textAlign: isAr ? TextAlign.right : TextAlign.left,
                      style: TextStyle(fontSize: 14, color: sub, height: 1.5),
                    ),

                    const SizedBox(height: 44),

                    // ── Card ──
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: AppRadius.bxl,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withOpacity(isDark ? 0.4 : 0.06),
                            blurRadius: 40,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Phone number (= login username)
                          FieldLabel(text: 'Numéro de téléphone'),
                          const SizedBox(height: 8),
                          AppInputField(
                            controller: _userCtrl,
                            hint: '+213 6XX XX XX XX',
                            prefixIcon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 18),

                          // Password
                          FieldLabel(text: s.passwordLabel),
                          const SizedBox(height: 8),
                          AppInputField(
                            controller: _passCtrl,
                            hint: '••••••••',
                            prefixIcon: Icons.lock_outline_rounded,
                            obscure: _obscure,
                            suffix: GestureDetector(
                              onTap: () =>
                                  setState(() => _obscure = !_obscure),
                              child: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: sub,
                                size: 18,
                              ),
                            ),
                          ),

                          if (_error != null) ErrorRow(text: _error!),

                          const SizedBox(height: 24),

                          PrimaryButton(
                            label: s.signIn,
                            loading: _loading,
                            onTap: _login,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Sign-up link
                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          PageRouteBuilder(
                            pageBuilder: (_, a, __) => const SignupScreen(),
                            transitionsBuilder: (_, a, __, child) =>
                                FadeTransition(opacity: a, child: child),
                            transitionDuration:
                                const Duration(milliseconds: 350),
                          ),
                        ),
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(fontSize: 13, color: sub),
                            children: [
                              const TextSpan(text: 'Pas encore de compte ? '),
                              TextSpan(
                                text: "S'inscrire",
                                style: TextStyle(
                                    color: cyan,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                    Center(
                      child: Text(s.footer,
                          style: TextStyle(fontSize: 12, color: sub)),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}