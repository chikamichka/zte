import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/app_theme.dart';
import '../../../l10n/app_strings.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/app_widgets.dart';
import 'zte_pending_screen.dart';

/// The 58 Algerian wilayas (French names), in official numbering order.
const List<String> kAlgeriaWilayas = [
  'Adrar', 'Chlef', 'Laghouat', 'Oum El Bouaghi', 'Batna', 'Béjaïa',
  'Biskra', 'Béchar', 'Blida', 'Bouira', 'Tamanrasset', 'Tébessa',
  'Tlemcen', 'Tiaret', 'Tizi Ouzou', 'Alger', 'Djelfa', 'Jijel',
  'Sétif', 'Saïda', 'Skikda', 'Sidi Bel Abbès', 'Annaba', 'Guelma',
  'Constantine', 'Médéa', 'Mostaganem', "M'Sila", 'Mascara', 'Ouargla',
  'Oran', 'El Bayadh', 'Illizi', 'Bordj Bou Arréridj', 'Boumerdès',
  'El Tarf', 'Tindouf', 'Tissemsilt', 'El Oued', 'Khenchela',
  'Souk Ahras', 'Tipaza', 'Mila', 'Aïn Defla', 'Naâma',
  'Aïn Témouchent', 'Ghardaïa', 'Relizane', "Timimoun",
  'Bordj Badji Mokhtar', 'Ouled Djellal', 'Béni Abbès', 'In Salah',
  'In Guezzam', 'Touggourt', 'Djanet', "El M'Ghair", 'El Meniaa',
];

class ZteRegisterScreen extends StatefulWidget {
  const ZteRegisterScreen({super.key});

  @override
  State<ZteRegisterScreen> createState() => _ZteRegisterScreenState();
}

class _ZteRegisterScreenState extends State<ZteRegisterScreen> {
  final _authService = AuthService();
  final _storeNameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  String? _wilaya;
  bool _loading = false;
  String? _error;
  bool _showStoreNameError = false;
  bool _showWilayaError = false;

  @override
  void dispose() {
    _storeNameCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final storeName = _storeNameCtrl.text.trim();
    final missingStore = storeName.isEmpty;
    final missingWilaya = _wilaya == null;

    setState(() {
      _showStoreNameError = missingStore;
      _showWilayaError = missingWilaya;
    });

    if (missingStore || missingWilaya) {
      setState(() => _error = S.of(context).registrationRequired);
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      await _authService.activateZte(
        storeName: storeName,
        wilaya: _wilaya!,
        address: _addressCtrl.text.trim(),
      );

      // Pull the fresh profile so the local user reflects the new
      // "pending" status (the /activate response itself doesn't return it).
      await _authService.refreshProfile();

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ZtePendingScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s  = S.of(context);
    final t  = AppTheme.of(context);
    final bg = t.isDark ? const Color(0xFF080808) : const Color(0xFFF4F7FB);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: const BackButton(),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: AppColors.cyanGlow,
                  borderRadius: AppRadius.bmd,
                ),
                child: const Icon(Icons.storefront_rounded,
                    color: AppColors.cyan, size: 28),
              ),
              const SizedBox(height: 24),

              Text(
                s.zteRegisterTitle,
                style: GoogleFonts.dmSans(
                  fontSize: 26,
                  height: 1.15,
                  color: t.fg,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                s.zteRegisterSubtitle,
                style: TextStyle(fontSize: 14, color: t.sub, height: 1.5),
              ),

              const SizedBox(height: 32),

              FieldLabel(text: s.storeNameLabel),
              const SizedBox(height: 8),
              AppInputField(
                controller: _storeNameCtrl,
                hint: s.storeNameHint,
                prefixIcon: Icons.store_rounded,
                hasError: _showStoreNameError,
                onChanged: (_) {
                  if (_showStoreNameError) {
                    setState(() => _showStoreNameError = false);
                  }
                },
              ),

              const SizedBox(height: 20),

              FieldLabel(text: s.wilayaSelectLabel),
              const SizedBox(height: 8),
              _WilayaDropdown(
                value: _wilaya,
                hasError: _showWilayaError,
                onChanged: (v) => setState(() {
                  _wilaya = v;
                  _showWilayaError = false;
                }),
              ),

              const SizedBox(height: 20),

              FieldLabel(text: s.addressLabel),
              const SizedBox(height: 8),
              AppInputField(
                controller: _addressCtrl,
                hint: s.addressHint,
                prefixIcon: Icons.location_on_outlined,
              ),

              if (_error != null) ErrorRow(text: _error!),

              const SizedBox(height: 28),

              PrimaryButton(
                label: s.submitRegistration,
                loading: _loading,
                onTap: _submit,
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _WilayaDropdown extends StatelessWidget {
  final String? value;
  final bool hasError;
  final ValueChanged<String?> onChanged;

  const _WilayaDropdown({
    required this.value,
    required this.hasError,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final borderC = hasError ? Colors.redAccent : t.borderColor;

    return Container(
      decoration: BoxDecoration(
        color: t.inputFill,
        borderRadius: AppRadius.bsm,
        border: Border.all(color: borderC, width: hasError ? 1.5 : 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButtonFormField<String>(
          value: value,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: t.sub),
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.map_outlined,
                color: value != null ? AppColors.cyan : t.sub, size: 18),
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          ),
          hint: Text(S.of(context).wilayaSelectLabel,
              style: TextStyle(color: t.sub, fontSize: 14)),
          style: TextStyle(fontSize: 14, color: t.fg, fontWeight: FontWeight.w500),
          dropdownColor: t.surface,
          borderRadius: AppRadius.bsm,
          items: kAlgeriaWilayas
              .map((w) => DropdownMenuItem(value: w, child: Text(w)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}