import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../l10n/app_strings.dart';
import '../widgets/app_widgets.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with TickerProviderStateMixin {
  final _nameCtrl     = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _phoneCtrl    = TextEditingController();
  final _storeCtrl    = TextEditingController();
  final _locationCtrl = TextEditingController();

  bool _loading = false;
  String? _error;

  // ── Step tracking (2-step form for less overwhelm) ──────────────────────
  int _step = 0; // 0 = identity, 1 = business

  late final AnimationController _entranceCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 650));

  late final Animation<double> _entranceFade =
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut);

  late final Animation<double> _entranceSlide =
      Tween<double>(begin: 48, end: 0).animate(
          CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOutCubic));

  // Step transition
  late final AnimationController _stepCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 380));

  late final Animation<double> _stepFade =
      CurvedAnimation(parent: _stepCtrl, curve: Curves.easeInOut);

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 150), _entranceCtrl.forward);
    _stepCtrl.value = 1.0;
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _stepCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _storeCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _nextStep() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);

    if (_step == 0) {
      if (_nameCtrl.text.isEmpty ||
          _emailCtrl.text.isEmpty ||
          _phoneCtrl.text.isEmpty) {
        setState(() => _error = 'Veuillez remplir tous les champs obligatoires.');
        return;
      }
      if (!_emailCtrl.text.contains('@')) {
        setState(() => _error = 'Adresse e-mail invalide.');
        return;
      }
      // Animate step transition
      await _stepCtrl.reverse();
      setState(() => _step = 1);
      await _stepCtrl.forward();
    } else {
      if (_storeCtrl.text.isEmpty) {
        setState(() => _error = 'Le nom de votre boutique est requis.');
        return;
      }
      setState(() { _loading = true; _error = null; });
      await Future.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;
      setState(() => _loading = false);
      // TODO: Navigate to home or verification screen
      Navigator.of(context).pop();
    }
  }

  void _prevStep() async {
    FocusScope.of(context).unfocus();
    await _stepCtrl.reverse();
    setState(() { _step = 0; _error = null; });
    await _stepCtrl.forward();
  }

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
      body: Stack(
        children: [
          // ── Content ─────────────────────────────────────────────────────
          SafeArea(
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

                    // Back button
                    GestureDetector(
                      onTap: _step == 1
                          ? _prevStep
                          : () => Navigator.of(context).pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: AppRadius.bsm,
                          border: Border.all(color: border, width: 0.8),
                        ),
                        child: Icon(Icons.arrow_back_rounded,
                            color: fg, size: 18),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Logo
                    Image.asset('assets/images/ZTE-logo.png', width: 64),

                    const SizedBox(height: 28),

                    // Step indicator
                    _StepIndicator(currentStep: _step, totalSteps: 2, cyan: cyan, sub: sub),

                    const SizedBox(height: 24),

                    // Headline
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Column(
                        key: ValueKey(_step),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _step == 0
                                ? 'Nouveau\ncompte.'
                                : 'Infos\nboutique.',
                            style: TextStyle(
                              fontSize: 38,
                              height: 1.1,
                              color: fg,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -1.0,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _step == 0
                                ? 'Rejoignez des milliers de revendeurs qui font confiance à notre plateforme.'
                                : 'Ces informations nous aident à personnaliser votre expérience.',
                            style: TextStyle(
                                fontSize: 13, color: sub, height: 1.55),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 36),

                    // ── Card ────────────────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: AppRadius.bxl,
                        boxShadow: [
                          BoxShadow(
                            color:
                                Colors.black.withOpacity(isDark ? 0.5 : 0.07),
                            blurRadius: 48,
                            offset: const Offset(0, 20),
                          ),
                        ],
                        border: Border.all(color: border, width: 0.8),
                      ),
                      child: FadeTransition(
                        opacity: _stepFade,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          child: _step == 0
                              ? _StepOne(
                                  key: const ValueKey(0),
                                  nameCtrl: _nameCtrl,
                                  emailCtrl: _emailCtrl,
                                  phoneCtrl: _phoneCtrl,
                                  sub: sub,
                                )
                              : _StepTwo(
                                  key: const ValueKey(1),
                                  storeCtrl: _storeCtrl,
                                  locationCtrl: _locationCtrl,
                                  sub: sub,
                                ),
                        ),
                      ),
                    ),

                    // Error
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      ErrorRow(text: _error!),
                    ],

                    const SizedBox(height: 20),

                    // CTA button
                    PrimaryButton(
                      label: _step == 0 ? 'Continuer' : 'Créer mon compte',
                      loading: _loading,
                      onTap: _nextStep,
                    ),

                    const SizedBox(height: 28),

                    // Sign-in link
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
                                  color: cyan,
                                  fontWeight: FontWeight.w600,
                                ),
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
        ],
      ),
    );
  }
}

// ─── Step 1 — Identity ───────────────────────────────────────────────────────
class _StepOne extends StatelessWidget {
  final TextEditingController nameCtrl, emailCtrl, phoneCtrl;
  final Color sub;
  const _StepOne({
    super.key,
    required this.nameCtrl,
    required this.emailCtrl,
    required this.phoneCtrl,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(text: 'Votre prénom & nom'),
        const SizedBox(height: 8),
        AppInputField(
          controller: nameCtrl,
          hint: 'Ex : Karim Bensalem',
          prefixIcon: Icons.person_outline_rounded,
        ),
        const SizedBox(height: 18),

        FieldLabel(text: 'Adresse e-mail'),
        const SizedBox(height: 8),
        AppInputField(
          controller: emailCtrl,
          hint: 'vous@exemple.com',
          prefixIcon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 18),

        FieldLabel(text: 'Numéro de téléphone'),
        const SizedBox(height: 8),
        AppInputField(
          controller: phoneCtrl,
          hint: '+213 6XX XX XX XX',
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
        ),

        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'Nous vous enverrons un code de confirmation.',
            style: TextStyle(fontSize: 11, color: sub, height: 1.4),
          ),
        ),
      ],
    );
  }
}

// ─── Step 2 — Business ───────────────────────────────────────────────────────
class _StepTwo extends StatelessWidget {
  final TextEditingController storeCtrl, locationCtrl;
  final Color sub;
  const _StepTwo({
    super.key,
    required this.storeCtrl,
    required this.locationCtrl,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(text: 'Nom de la boutique'),
        const SizedBox(height: 8),
        AppInputField(
          controller: storeCtrl,
          hint: 'Ex : TechStore Alger',
          prefixIcon: Icons.storefront_outlined,
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'Ce nom sera visible par vos clients.',
            style: TextStyle(fontSize: 11, color: sub, height: 1.4),
          ),
        ),
        const SizedBox(height: 20),

        Row(
          children: [
            FieldLabel(text: 'Adresse (optionnel)'),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.cyanGlow,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Optionnel',
                style: TextStyle(
                    fontSize: 10,
                    color: AppColors.cyan,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AppInputField(
          controller: locationCtrl,
          hint: 'Ex : Alger Centre, Wilaya d\'Alger',
          prefixIcon: Icons.location_on_outlined,
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'Facilite la livraison et la mise en relation avec les clients proches.',
            style: TextStyle(fontSize: 11, color: sub, height: 1.4),
          ),
        ),
      ],
    );
  }
}

// ─── Step Indicator ──────────────────────────────────────────────────────────
class _StepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final Color cyan;
  final Color sub;
  const _StepIndicator({
    required this.currentStep,
    required this.totalSteps,
    required this.cyan,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (i) {
        final active   = i == currentStep;
        final done     = i < currentStep;
        final inactive = !active && !done;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            height: 4,
            width: active ? 32 : 16,
            decoration: BoxDecoration(
              color: inactive
                  ? sub.withOpacity(0.25)
                  : done
                      ? cyan.withOpacity(0.45)
                      : cyan,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }),
    );
  }
}