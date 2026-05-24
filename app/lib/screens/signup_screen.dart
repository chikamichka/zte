import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../services/auth_service.dart';

// Algeria wilayas
const List<String> _wilayas = [
  'Adrar', 'Chlef', 'Laghouat', 'Oum El Bouaghi', 'Batna', 'Béjaïa',
  'Biskra', 'Béchar', 'Blida', 'Bouira', 'Tamanrasset', 'Tébessa',
  'Tlemcen', 'Tiaret', 'Tizi Ouzou', 'Alger', 'Djelfa', 'Jijel',
  'Sétif', 'Saïda', 'Skikda', 'Sidi Bel Abbès', 'Annaba', 'Guelma',
  'Constantine', 'Médéa', 'Mostaganem', 'M\'Sila', 'Mascara', 'Ouargla',
  'Oran', 'El Bayadh', 'Illizi', 'Bordj Bou Arréridj', 'Boumerdès',
  'El Tarf', 'Tindouf', 'Tissemsilt', 'El Oued', 'Khenchela',
  'Souk Ahras', 'Tipaza', 'Mila', 'Aïn Defla', 'Naâma', 'Aïn Témouchent',
  'Ghardaïa', 'Relizane',
  'Timimoun', 'Bordj Badji Mokhtar', 'Ouled Djellal', 'Béni Abbès',
  'In Salah', 'In Guezzam', 'Touggourt', 'Djanet', 'El M\'Ghair', 'El Meniaa',
  'Aflou', 'Barika', 'El Kantara', 'Bir El Ater', 'El Aricha',
  'Ksar Chellala', 'Aïn Oussera', 'Messaad', 'Ksar El Boukhari',
  'Boussaâda', 'El Abiodh Sidi Cheikh',
];

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with TickerProviderStateMixin {
  // Step 1 — identity
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _obscure    = true;
  final _passCtrl  = TextEditingController();

  // Step 2 — business
  final _storeCtrl   = TextEditingController(); // maps to PDVRegisterRequest.name (store name)
  final _addressCtrl = TextEditingController();
  String? _selectedWilaya;

  bool    _loading = false;
  String? _error;
  int     _step    = 0;

  final _authService = AuthService();

  late final AnimationController _entranceCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 650));
  late final Animation<double> _entranceFade =
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut);
  late final Animation<double> _entranceSlide =
      Tween<double>(begin: 48, end: 0).animate(
          CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOutCubic));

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
    _passCtrl.dispose();
    _storeCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  // ── Validation ──────────────────────────────────────────────────────────────

  String? _validateStep0() {
    if (_nameCtrl.text.trim().isEmpty ||
        _emailCtrl.text.trim().isEmpty ||
        _passCtrl.text.isEmpty) {
      return 'Veuillez remplir tous les champs obligatoires.';
    }
    if (!_emailCtrl.text.contains('@')) return 'Adresse e-mail invalide.';
    if (_passCtrl.text.length < 6)
      return 'Le mot de passe doit contenir au moins 6 caractères.';
    return null;
  }

  String? _validateStep1() {
    if (_storeCtrl.text.trim().isEmpty)
      return 'Le nom du point de vente est requis.';
    return null;
  }

  // ── Navigation ──────────────────────────────────────────────────────────────

  Future<void> _nextStep() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);

    if (_step == 0) {
      final err = _validateStep0();
      if (err != null) { setState(() => _error = err); return; }
      await _stepCtrl.reverse();
      setState(() => _step = 1);
      await _stepCtrl.forward();
    } else {
      final err = _validateStep1();
      if (err != null) { setState(() => _error = err); return; }
      await _register();
    }
  }

  void _prevStep() async {
    FocusScope.of(context).unfocus();
    await _stepCtrl.reverse();
    setState(() { _step = 0; _error = null; });
    await _stepCtrl.forward();
  }

  // ── API call ─────────────────────────────────────────────────────────────────

  Future<void> _register() async {
    setState(() { _loading = true; _error = null; });
    try {
      // Backend PDVRegisterRequest:
      //   name    = store/PDV name  (from _storeCtrl)
      //   email   = login email     (from _emailCtrl)
      //   password                  (from _passCtrl)
      //   phone   (optional)        (from _phoneCtrl)
      //   address (optional)        (from _addressCtrl)
      //   wilaya  (optional)        (from _selectedWilaya)
      final message = await _authService.register(
        name:     _storeCtrl.text.trim(),
        email:    _emailCtrl.text.trim(),
        password: _passCtrl.text,
        phone:    _phoneCtrl.text.trim(),
        address:  _addressCtrl.text.trim(),
        wilaya:   _selectedWilaya,
      );

      if (!mounted) return;
      setState(() => _loading = false);

      // Show success dialog then go back to login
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
      body: Stack(
        children: [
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

                    // Back / prev-step button
                    GestureDetector(
                      onTap: _step == 1
                          ? _prevStep
                          : () => Navigator.of(context).pop(),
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

                    _StepIndicator(
                        currentStep: _step, totalSteps: 2,
                        cyan: cyan, sub: sub),
                    const SizedBox(height: 24),

                    // Headline
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Column(
                        key: ValueKey(_step),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _step == 0 ? 'Nouveau\ncompte.' : 'Infos\nboutique.',
                            style: TextStyle(
                              fontSize: 38, height: 1.1, color: fg,
                              fontWeight: FontWeight.w700, letterSpacing: -1.0,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _step == 0
                                ? 'Rejoignez des milliers de revendeurs ZTE en Algérie.'
                                : 'Ces informations nous aident à activer votre compte PDV.',
                            style: TextStyle(fontSize: 13, color: sub, height: 1.55),
                          ),
                        ],
                      ),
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
                                  passCtrl: _passCtrl,
                                  obscure: _obscure,
                                  onToggleObscure: () =>
                                      setState(() => _obscure = !_obscure),
                                  sub: sub,
                                )
                              : _StepTwo(
                                  key: const ValueKey(1),
                                  storeCtrl: _storeCtrl,
                                  addressCtrl: _addressCtrl,
                                  selectedWilaya: _selectedWilaya,
                                  onWilayaChanged: (v) =>
                                      setState(() => _selectedWilaya = v),
                                  sub: sub,
                                  isDark: isDark,
                                  border: border,
                                  fg: fg,
                                ),
                        ),
                      ),
                    ),

                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      ErrorRow(text: _error!),
                    ],

                    const SizedBox(height: 20),

                    PrimaryButton(
                      label: _step == 0 ? 'Continuer' : 'Créer mon compte',
                      loading: _loading,
                      onTap: _nextStep,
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
        ],
      ),
    );
  }
}

// ─── Step 1 — Identity + Password ────────────────────────────────────────────

class _StepOne extends StatelessWidget {
  final TextEditingController nameCtrl, emailCtrl, phoneCtrl, passCtrl;
  final bool obscure;
  final VoidCallback onToggleObscure;
  final Color sub;

  const _StepOne({
    super.key,
    required this.nameCtrl,
    required this.emailCtrl,
    required this.phoneCtrl,
    required this.passCtrl,
    required this.obscure,
    required this.onToggleObscure,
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
        const SizedBox(height: 18),

        FieldLabel(text: 'Mot de passe'),
        const SizedBox(height: 8),
        AppInputField(
          controller: passCtrl,
          hint: 'Min. 6 caractères',
          prefixIcon: Icons.lock_outline_rounded,
          obscure: obscure,
          suffix: GestureDetector(
            onTap: onToggleObscure,
            child: Icon(
              obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: sub,
              size: 18,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'Ce mot de passe sera utilisé pour vous connecter.',
            style: TextStyle(fontSize: 11, color: sub, height: 1.4),
          ),
        ),
      ],
    );
  }
}

// ─── Step 2 — Store info ──────────────────────────────────────────────────────

class _StepTwo extends StatelessWidget {
  final TextEditingController storeCtrl, addressCtrl;
  final String? selectedWilaya;
  final ValueChanged<String?> onWilayaChanged;
  final Color sub, fg, border;
  final bool isDark;

  const _StepTwo({
    super.key,
    required this.storeCtrl,
    required this.addressCtrl,
    required this.selectedWilaya,
    required this.onWilayaChanged,
    required this.sub,
    required this.fg,
    required this.border,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF111111) : Colors.white;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(text: 'Nom du point de vente'),
        const SizedBox(height: 8),
        AppInputField(
          controller: storeCtrl,
          hint: 'Ex : TechStore Alger',
          prefixIcon: Icons.storefront_outlined,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'Ce nom sera visible dans le système de gestion.',
            style: TextStyle(fontSize: 11, color: sub, height: 1.4),
          ),
        ),
        const SizedBox(height: 20),

        // Wilaya dropdown
        Row(
          children: [
            FieldLabel(text: 'Wilaya'),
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
        Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: AppRadius.bmd,
            border: Border.all(color: border, width: 0.8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: selectedWilaya,
              hint: Text('Sélectionner une wilaya',
                  style: TextStyle(color: sub, fontSize: 14)),
              icon: Icon(Icons.keyboard_arrow_down_rounded,
                  color: sub, size: 20),
              dropdownColor: cardBg,
              style: TextStyle(color: fg, fontSize: 14),
              onChanged: onWilayaChanged,
              items: _wilayas
                  .map((w) => DropdownMenuItem(value: w, child: Text(w)))
                  .toList(),
            ),
          ),
        ),
        const SizedBox(height: 20),

        Row(
          children: [
            FieldLabel(text: 'Adresse'),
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
          controller: addressCtrl,
          hint: 'Ex : Rue Didouche Mourad, Alger Centre',
          prefixIcon: Icons.location_on_outlined,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'Facilite la mise en relation avec les clients proches.',
            style: TextStyle(fontSize: 11, color: sub, height: 1.4),
          ),
        ),
      ],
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
        padding: const EdgeInsets.all(28),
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
                child: const Text('Compris', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Step Indicator ───────────────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  final int currentStep, totalSteps;
  final Color cyan, sub;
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