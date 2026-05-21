import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_theme.dart';
import '../l10n/app_strings.dart';
import '../widgets/app_widgets.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  late final AnimationController _bgCtrl = AnimationController(
      vsync: this, duration: const Duration(seconds: 20))
    ..repeat();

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
    _bgCtrl.dispose();
    _formCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final s = S.of(context);
    FocusScope.of(context).unfocus();
    if (_userCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = s.fillAllFields);
      return;
    }
    setState(() { _loading = true; _error = null; });
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, a, __) => const HomeScreen(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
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
          // ── Animated grid background ──
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgCtrl,
              builder: (_, __) => CustomPaint(
                painter: _GridPainter(progress: _bgCtrl.value, isDark: isDark),
              ),
            ),
          ),

          // ── Form ──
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
                      alignment: isAr ? Alignment.centerRight : Alignment.centerLeft,
                      child: Image.asset('assets/images/ZTE-logo.png', width: 72),
                    ),
                    const SizedBox(height: 40),

                    // Headline
                    Text(
                      s.welcomeBack,
                      textAlign: isAr ? TextAlign.right : TextAlign.left,
                      style: isAr
                          ? TextStyle(
                              fontSize: 38, height: 1.2,
                              color: fg, fontWeight: FontWeight.w800)
                          : GoogleFonts.dmSerifDisplay(
                              fontSize: 44, height: 1.05,
                              color: fg, fontStyle: FontStyle.italic),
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
                            color: Colors.black.withOpacity(isDark ? 0.4 : 0.06),
                            blurRadius: 40,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Username
                          FieldLabel(text: s.usernameLabel),
                          const SizedBox(height: 8),
                          AppInputField(
                            controller: _userCtrl,
                            hint: s.usernameHint,
                            prefixIcon: Icons.person_outline_rounded,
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
                              onTap: () => setState(() => _obscure = !_obscure),
                              child: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: sub,
                                size: 18,
                              ),
                            ),
                          ),

                          // Error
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

                    const SizedBox(height: 32),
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

// ─── Grid Painter ─────────────────────────────────────────────────────────────
class _GridPainter extends CustomPainter {
  final double progress;
  final bool isDark;
  const _GridPainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = (isDark ? Colors.white : AppColors.cyan)
          .withOpacity(isDark ? 0.03 : 0.04)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    const spacing = 32.0;
    final cols = (size.width / spacing).ceil() + 1;
    final rows = (size.height / spacing).ceil() + 1;
    for (int i = 0; i < cols; i++) {
      canvas.drawLine(
          Offset(i * spacing, 0), Offset(i * spacing, size.height), gridPaint);
    }
    for (int j = 0; j < rows; j++) {
      canvas.drawLine(
          Offset(0, j * spacing), Offset(size.width, j * spacing), gridPaint);
    }

    void drawDot(double x, double y, double r, double opacity) {
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()
          ..color = AppColors.cyan.withOpacity(opacity)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 2),
      );
    }

    drawDot((progress * size.width * 1.4) % size.width,
        (progress * size.height * 0.7) % size.height, 4, 0.5);
    drawDot(size.width - (progress * size.width * 1.1) % size.width,
        (progress * size.height * 1.3) % size.height, 3, 0.3);
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.progress != progress;
}