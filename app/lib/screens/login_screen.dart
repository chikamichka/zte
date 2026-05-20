import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../l10n/app_strings.dart';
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

  late AnimationController _bgCtrl;
  late AnimationController _formCtrl;
  late Animation<double> _formSlide;
  late Animation<double> _formFade;

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _formCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _formSlide = Tween<double>(begin: 40, end: 0).animate(
      CurvedAnimation(parent: _formCtrl, curve: Curves.easeOutCubic),
    );
    _formFade = CurvedAnimation(parent: _formCtrl, curve: Curves.easeOut);
    Future.delayed(const Duration(milliseconds: 200), () => _formCtrl.forward());

    // Rebuild when language changes
    languageNotifier.addListener(_onLangChange);
  }

  void _onLangChange() => setState(() {});

  @override
  void dispose() {
    languageNotifier.removeListener(_onLangChange);
    _bgCtrl.dispose();
    _formCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _login() async {
    final s = S.of(context);
    FocusScope.of(context).unfocus();
    if (_userCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = s.fillAllFields);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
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
    final s = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const cyan = Color(0xFF00AEEF);
    final bg = isDark ? const Color(0xFF080808) : const Color(0xFFF4F7FB);
    final cardBg = isDark ? const Color(0xFF111111) : Colors.white;
    final fg = isDark ? Colors.white : const Color(0xFF0D0D0D);
    final sub = isDark ? const Color(0xFF555555) : const Color(0xFFAAAAAA);
    final inputFill =
        isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF9FAFB);
    final borderCol =
        isDark ? const Color(0xFF242424) : const Color(0xFFE8ECF0);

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
                painter: _GridPainter(
                    progress: _bgCtrl.value, isDark: isDark),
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
                    offset: Offset(0, _formSlide.value),
                    child: child,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: languageNotifier.isAr
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 60),

                    // Logo
                    if (!languageNotifier.isAr)
                      Image.asset('assets/images/ZTE-logo.png', width: 72),
                    if (languageNotifier.isAr)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Image.asset('assets/images/ZTE-logo.png',
                            width: 72),
                      ),
                    const SizedBox(height: 40),

                    // Headline
                    Text(
                      s.welcomeBack,
                      textAlign:
                          languageNotifier.isAr ? TextAlign.right : TextAlign.left,
                      style: languageNotifier.isAr
                          ? TextStyle(
                              fontSize: 38,
                              height: 1.2,
                              color: fg,
                              fontWeight: FontWeight.w800,
                            )
                          : GoogleFonts.dmSerifDisplay(
                              fontSize: 44,
                              height: 1.05,
                              color: fg,
                              fontStyle: FontStyle.italic,
                            ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.signInSubtitle,
                      textAlign:
                          languageNotifier.isAr ? TextAlign.right : TextAlign.left,
                      style: TextStyle(fontSize: 14, color: sub, height: 1.5),
                    ),

                    const SizedBox(height: 44),

                    // ── Card ──
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: isDark
                            ? [
                                BoxShadow(
                                    color: Colors.black.withOpacity(0.4),
                                    blurRadius: 40,
                                    offset: const Offset(0, 16))
                              ]
                            : [
                                BoxShadow(
                                    color: Colors.black.withOpacity(0.06),
                                    blurRadius: 40,
                                    offset: const Offset(0, 16))
                              ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Username
                          _FieldLabel(text: s.usernameLabel, sub: sub),
                          const SizedBox(height: 8),
                          _InputField(
                            controller: _userCtrl,
                            hint: s.usernameHint,
                            prefixIcon: Icons.person_outline_rounded,
                            fill: inputFill,
                            border: borderCol,
                            fg: fg,
                            sub: sub,
                          ),
                          const SizedBox(height: 18),

                          // Password
                          _FieldLabel(text: s.passwordLabel, sub: sub),
                          const SizedBox(height: 8),
                          _InputField(
                            controller: _passCtrl,
                            hint: '••••••••',
                            prefixIcon: Icons.lock_outline_rounded,
                            fill: inputFill,
                            border: borderCol,
                            fg: fg,
                            sub: sub,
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

                          // Error
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(Icons.error_outline,
                                    color: Colors.redAccent, size: 14),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(_error!,
                                      style: const TextStyle(
                                          color: Colors.redAccent,
                                          fontSize: 12)),
                                ),
                              ],
                            ),
                          ],

                          const SizedBox(height: 24),

                          // Login button
                          GestureDetector(
                            onTap: _loading ? null : _login,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: double.infinity,
                              height: 52,
                              decoration: BoxDecoration(
                                color: _loading
                                    ? cyan.withOpacity(0.7)
                                    : cyan,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: cyan.withOpacity(
                                        isDark ? 0.35 : 0.25),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: _loading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2),
                                      )
                                    : Text(
                                        s.signIn,
                                        style: GoogleFonts.dmSans(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                              ),
                            ),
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

// ─── Field Label ──────────────────────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  final String text;
  final Color sub;
  const _FieldLabel({required this.text, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: sub,
            letterSpacing: 0.3));
  }
}

// ─── Input Field ──────────────────────────────────────────────────────────────
class _InputField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final Color fill, border, fg, sub;
  final bool obscure;
  final Widget? suffix;

  const _InputField({
    required this.controller,
    required this.hint,
    required this.prefixIcon,
    required this.fill,
    required this.border,
    required this.fg,
    required this.sub,
    this.obscure = false,
    this.suffix,
  });

  @override
  State<_InputField> createState() => _InputFieldState();
}

class _InputFieldState extends State<_InputField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    const cyan = Color(0xFF00AEEF);
    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: widget.fill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _focused ? cyan : widget.border,
            width: _focused ? 1.5 : 1,
          ),
        ),
        child: TextField(
          controller: widget.controller,
          obscureText: widget.obscure,
          style: TextStyle(
              fontSize: 14,
              color: widget.fg,
              fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(color: widget.sub, fontSize: 14),
            prefixIcon: Icon(widget.prefixIcon,
                color: _focused ? cyan : widget.sub, size: 18),
            suffixIcon: widget.suffix,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }
}

// ─── Grid Painter ─────────────────────────────────────────────────────────────
class _GridPainter extends CustomPainter {
  final double progress;
  final bool isDark;
  _GridPainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isDark ? Colors.white : const Color(0xFF00AEEF))
          .withOpacity(isDark ? 0.03 : 0.04)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    const spacing = 32.0;
    final cols = (size.width / spacing).ceil() + 1;
    final rows = (size.height / spacing).ceil() + 1;
    for (int i = 0; i < cols; i++) {
      canvas.drawLine(
          Offset(i * spacing, 0), Offset(i * spacing, size.height), paint);
    }
    for (int j = 0; j < rows; j++) {
      canvas.drawLine(
          Offset(0, j * spacing), Offset(size.width, j * spacing), paint);
    }

    final dotPaint = Paint()
      ..color = const Color(0xFF00AEEF).withOpacity(0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    final x = (progress * size.width * 1.4) % size.width;
    final y = (progress * size.height * 0.7) % size.height;
    canvas.drawCircle(Offset(x, y), 4, dotPaint);

    final dot2Paint = Paint()
      ..color = const Color(0xFF00AEEF).withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final x2 = size.width - (progress * size.width * 1.1) % size.width;
    final y2 = (progress * size.height * 1.3) % size.height;
    canvas.drawCircle(Offset(x2, y2), 3, dot2Paint);
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.progress != progress;
}
