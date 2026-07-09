import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'widgets/app_widgets.dart';
import 'services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with TickerProviderStateMixin {
  final _nameCtrl  = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  final _authService = AuthService();

  late final AnimationController _entranceCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 650));
  late final Animation<double> _entranceFade =
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut);
  late final Animation<double> _entranceSlide =
      Tween<double>(begin: 48, end: 0).animate(
          CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 150), _entranceCtrl.forward);
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  // ── Validation ──────────────────────────────────────────────────────────────

  String? _validate() {
    if (_nameCtrl.text.trim().isEmpty ||
        _phoneCtrl.text.trim().isEmpty ||
        _passCtrl.text.isEmpty) {
      return 'Veuillez remplir tous les champs.';
    }
    if (_passCtrl.text.length < 6) {
      return 'Le mot de passe doit contenir au moins 6 caractères.';
    }
    return null;
  }

  // ── API call ─────────────────────────────────────────────────────────────────

  Future<void> _register() async {
    FocusScope.of(context).unfocus();
    final err = _validate();
    if (err != null) {
      setState(() => _error = err);
      return;
    }

    setState(() { _loading = true; _error = null; });
    try {
      // Backend UserRegisterRequest: name, phone (= login), password.
      final message = await _authService.register(
        name:     _nameCtrl.text.trim(),
        phone:    _phoneCtrl.text.trim(),
        password: _passCtrl.text,
      );

      if (!mounted) return;
      setState(() => _loading = false);

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => _SuccessDialog(message: message),
      );
      if (mounted) Navigator.of(context).pop(); // back to login
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const cyan   = AppColors.cyan;
    final bg     = isDark ? const Color(0xFF080808) : const Color(0xFFF4F7FB);
    final cardBg = isDark ? const Color(0xFF111111) : Colors.white;
    final fg     = isDark ? Colors.white : const Color(0xFF0D0D0D);
    final sub    = isDark ? const Color(0xFF555555) : const Color(0xFFAAAAAA);
    final border = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFE8EDF2);

    return Scaffold(
      backgroundColor: bg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: AnimatedBuilder(
            animation: _entranceCtrl,
            builder: (_, child) => Opacity(
              opacity: _entranceFade.value,
              child: Transform.translate(
                  offset: Offset(0, _entranceSlide.value), child: child),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),

                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: AppRadius.bsm,
                      border: Border.all(color: border, width: 0.8),
                    ),
                    child: Icon(Icons.arrow_back_rounded, color: fg, size: 18),
                  ),
                ),

                const SizedBox(height: 32),
                Image.asset('assets/images/ZTE-logo.png', width: 64),
                const SizedBox(height: 28),

                Text(
                  'Nouveau\ncompte.',
                  style: TextStyle(
                    fontSize: 38, height: 1.1, color: fg,
                    fontWeight: FontWeight.w700, letterSpacing: -1.0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Créez votre compte, vous pourrez activer vos services ensuite.',
                  style: TextStyle(fontSize: 13, color: sub, height: 1.55),
                ),

                const SizedBox(height: 36),

                // ── Card ──
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: AppRadius.bxl,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.5 : 0.07),
                        blurRadius: 48,
                        offset: const Offset(0, 20),
                      ),
                    ],
                    border: Border.all(color: border, width: 0.8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FieldLabel(text: 'Votre prénom & nom'),
                      const SizedBox(height: 8),
                      AppInputField(
                        controller: _nameCtrl,
                        hint: 'Ex : Karim Bensalem',
                        prefixIcon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: 18),

                      FieldLabel(text: 'Numéro de téléphone'),
                      const SizedBox(height: 8),
                      AppInputField(
                        controller: _phoneCtrl,
                        hint: '+213 6XX XX XX XX',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Ce numéro sera votre identifiant de connexion.',
                          style: TextStyle(fontSize: 11, color: sub, height: 1.4),
                        ),
                      ),
                      const SizedBox(height: 18),

                      FieldLabel(text: 'Mot de passe'),
                      const SizedBox(height: 8),
                      AppInputField(
                        controller: _passCtrl,
                        hint: 'Min. 6 caractères',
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
                    ],
                  ),
                ),

                if (_error != null) ...[
                  const SizedBox(height: 12),
                  ErrorRow(text: _error!),
                ],

                const SizedBox(height: 20),

                PrimaryButton(
                  label: 'Créer mon compte',
                  loading: _loading,
                  onTap: _register,
                ),

                const SizedBox(height: 28),

                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(fontSize: 13, color: sub),
                        children: [
                          const TextSpan(text: 'Déjà membre ? '),
                          TextSpan(
                            text: 'Se connecter',
                            style: TextStyle(
                                color: cyan, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),
                Center(
                  child: Text(
                    '© ZTE Algeria · Tous droits réservés',
                    style: TextStyle(fontSize: 11, color: sub),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Success Dialog ───────────────────────────────────────────────────────────

class _SuccessDialog extends StatelessWidget {
  final String message;
  const _SuccessDialog({required this.message});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg     = isDark ? const Color(0xFF111111) : Colors.white;
    final fg     = isDark ? Colors.white : const Color(0xFF0D0D0D);
    final sub    = isDark ? const Color(0xFF888888) : const Color(0xFF666666);

    return Dialog(
      backgroundColor: bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: AppColors.cyanGlow,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  color: AppColors.cyan, size: 32),
            ),
            const SizedBox(height: 20),
            Text('Compte créé !',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w700, color: fg)),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: sub, height: 1.5),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.cyan,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Compris',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}