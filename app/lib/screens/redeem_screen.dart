import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_theme.dart';
import '../l10n/app_strings.dart';
import '../widgets/app_widgets.dart';

// ─── Operator model ───────────────────────────────────────────────────────────
class _Operator {
  final String id, name, taglineKey;
  final Color primary, secondary;
  final String logoAsset;
  final bool logoIsSvg;
  final List<String> services;

  const _Operator({
    required this.id,
    required this.name,
    required this.taglineKey,
    required this.primary,
    required this.secondary,
    required this.logoAsset,
    this.logoIsSvg = true,
    required this.services,
  });
}

const _operators = [
  _Operator(
    id: 'djezzy', name: 'Djezzy', taglineKey: 'mobile',
    primary: Color(0xFFE8390E), secondary: Color(0xFFFF6B3D),
    logoAsset: 'assets/logos/Logo_Djezzy_2015.png', logoIsSvg: false,
    services: ['topup'],
  ),
  _Operator(
    id: 'mobilis', name: 'Mobilis', taglineKey: 'mobile',
    primary: Color(0xFF3FAE2A), secondary: Color(0xFF5FD043),
    logoAsset: 'assets/logos/Mobilis.png', logoIsSvg: false,
    services: ['topup'],
  ),
  _Operator(
    id: 'ooredoo', name: 'Ooredoo', taglineKey: 'mobile',
    primary: Color(0xFFED1C24), secondary: Color(0xFFFF4D53),
    logoAsset: 'assets/logos/ooredoo.png', logoIsSvg: false,
    services: ['topup'],
  ),
  _Operator(
    id: 'idoom_adsl', name: 'Idoom ADSL', taglineKey: 'adsl',
    primary: Color(0xFF6B21A8), secondary: Color(0xFF9333EA),
    logoAsset: 'assets/logos/Idoom_adsl.png', logoIsSvg: false,
    services: ['adsl'],
  ),
  _Operator(
    id: 'idoom_4g', name: 'Idoom 4G', taglineKey: '4g',
    primary: Color(0xFF1D4ED8), secondary: Color(0xFF3B82F6),
    logoAsset: 'assets/logos/idoom-4g-seeklogo.png', logoIsSvg: false,
    services: ['4g'],
  ),
];

const _quickAmounts = [100, 200, 300, 500, 1000, 2000];

// ─── Redeem Screen ────────────────────────────────────────────────────────────
class RedeemScreen extends StatefulWidget {
  const RedeemScreen({super.key});
  @override
  State<RedeemScreen> createState() => _RedeemScreenState();
}

class _RedeemScreenState extends State<RedeemScreen> {
  double _credit = 12500;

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

  void _openOperator(_Operator op) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RechargeSheet(
        operator: op,
        credit: _credit,
        onSuccess: (amount) {
          setState(() => _credit -= amount);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(S.of(context).rechargeSuccess),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: AppRadius.bsm),
          ));
        },
      ),
    );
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // ── Header ──
              Text(s.redeemTitle,
                  style: GoogleFonts.dmSans(
                      fontSize: 26, fontWeight: FontWeight.w800,
                      color: t.fg, letterSpacing: -0.5)),
              const SizedBox(height: 4),
              Text(s.redeemSubtitle,
                  style: TextStyle(fontSize: 13, color: t.sub)),

              const SizedBox(height: 20),
              _CreditBalanceCard(credit: _credit, isDark: t.isDark),
              const SizedBox(height: 28),

              Text(s.redeemSubtitle,
                  style: TextStyle(
                      fontSize: 13, color: t.sub, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),

              ..._operators.map((op) => _OperatorCard(
                    operator: op,
                    onTap: () => _openOperator(op),
                  )),

              const SizedBox(height: 16),

              // ── Info banner ──
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cyan.withOpacity(0.07),
                  borderRadius: AppRadius.bsm,
                  border: Border.all(color: AppColors.cyan.withOpacity(0.15)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        color: AppColors.cyan, size: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(s.redeemInfo,
                          style: TextStyle(
                              fontSize: 12,
                              color: AppColors.cyan.withOpacity(0.85),
                              height: 1.5)),
                    ),
                  ],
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

// ─── Credit Balance Card ──────────────────────────────────────────────────────
class _CreditBalanceCard extends StatelessWidget {
  final double credit;
  final bool isDark;
  const _CreditBalanceCard({required this.credit, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.cyan, AppColors.cyanDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppRadius.bxl,
        boxShadow: [
          BoxShadow(
            color: AppColors.cyan.withOpacity(isDark ? 0.2 : 0.3),
            blurRadius: 24, offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.availableCredit,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 12, letterSpacing: 0.3)),
          const SizedBox(height: 10),
          Text.rich(TextSpan(children: [
            TextSpan(
              text: credit.toStringAsFixed(0).replaceAllMapped(
                RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
                (m) => '${m[1]} ',
              ),
              style: const TextStyle(
                  color: Colors.white, fontSize: 38,
                  fontWeight: FontWeight.w800, letterSpacing: -1.5, height: 1),
            ),
            const TextSpan(
              text: '  DZD',
              style: TextStyle(
                  color: Colors.white60, fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ])),
          const SizedBox(height: 16),
          Text(s.willDeduct,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.7), fontSize: 12)),
        ],
      ),
    );
  }
}

// ─── Operator Card ────────────────────────────────────────────────────────────
class _OperatorCard extends StatelessWidget {
  final _Operator operator;
  final VoidCallback onTap;

  const _OperatorCard({required this.operator, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t  = AppTheme.of(context);
    final op = operator;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: AppRadius.bmd,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: op.primary.withOpacity(0.1),
                borderRadius: AppRadius.bsm,
              ),
              child: ClipRRect(
                borderRadius: AppRadius.bsm,
                child: Image.asset(op.logoAsset, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(op.name,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15, color: t.fg)),
                  const SizedBox(height: 3),
                  Text(op.taglineKey,
                      style: TextStyle(fontSize: 12, color: t.sub)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: [op.primary, op.secondary],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Recharger',
                  style: TextStyle(
                      color: Colors.white, fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Recharge Sheet ───────────────────────────────────────────────────────────
class _RechargeSheet extends StatefulWidget {
  final _Operator operator;
  final double credit;
  final void Function(double) onSuccess;

  const _RechargeSheet({
    required this.operator,
    required this.credit,
    required this.onSuccess,
  });

  @override
  State<_RechargeSheet> createState() => _RechargeSheetState();
}

class _RechargeSheetState extends State<_RechargeSheet> {
  final _phoneCtrl  = TextEditingController();
  final _customCtrl = TextEditingController();
  int? _selectedAmount;
  bool _useCustom = false;
  String? _phoneError, _amountError;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _customCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final s   = S.of(context);
    final op  = widget.operator;
    bool ok   = true;

    // Phone validation
    final phone = _phoneCtrl.text.trim();
    if (!RegExp(r'^(05|06|07)\d{8}$').hasMatch(phone)) {
      setState(() => _phoneError = s.invalidPhone);
      ok = false;
    }

    // Amount validation
    int? amount;
    if (_useCustom) {
      amount = int.tryParse(_customCtrl.text.trim());
      if (amount == null || amount <= 0) {
        setState(() => _amountError = s.selectAmountFirst);
        ok = false;
      }
    } else if (_selectedAmount == null) {
      setState(() => _amountError = s.selectAmountFirst);
      ok = false;
    } else {
      amount = _selectedAmount;
    }

    if (!ok || amount == null) return;

    if (amount > widget.credit) {
      setState(() => _amountError = s.insufficientCredit);
      return;
    }

    Navigator.pop(context);
    widget.onSuccess(amount.toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final s  = S.of(context);
    final t  = AppTheme.of(context);
    final op = widget.operator;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SheetHandle(),
              const SizedBox(height: 20),

              // ── Operator header ──
              Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: op.primary.withOpacity(0.1),
                      borderRadius: AppRadius.bsm,
                    ),
                    child: ClipRRect(
                      borderRadius: AppRadius.bsm,
                      child: Image.asset(op.logoAsset, fit: BoxFit.contain),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(op.name,
                          style: GoogleFonts.dmSans(
                              fontSize: 18, fontWeight: FontWeight.w800,
                              color: t.fg)),
                      Text(s.confirmTopUp,
                          style: TextStyle(fontSize: 13, color: t.sub)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Phone ──
              FieldLabel(text: s.phoneNumber),
              const SizedBox(height: 8),
              AppInputField(
                controller: _phoneCtrl,
                hint: s.phoneHint,
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                accentColor: op.primary,
                hasError: _phoneError != null,
                onChanged: (_) => setState(() => _phoneError = null),
              ),
              if (_phoneError != null) ErrorRow(text: _phoneError!),

              const SizedBox(height: 20),

              // ── Amount label ──
              FieldLabel(text: s.selectAmount),
              const SizedBox(height: 12),

              // Quick amounts grid
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 2.2,
                children: _quickAmounts.map((a) {
                  final selected = !_useCustom && _selectedAmount == a;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedAmount = a;
                      _useCustom     = false;
                      _amountError   = null;
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: selected
                            ? op.primary.withOpacity(0.1)
                            : t.inputFill,
                        borderRadius: AppRadius.bsm,
                        border: Border.all(
                          color: selected ? op.primary : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text('$a DZD',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: selected ? op.primary : t.sub,
                            )),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 10),

              // Custom amount toggle
              GestureDetector(
                onTap: () => setState(() {
                  _useCustom     = !_useCustom;
                  _selectedAmount = null;
                  _amountError   = null;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: _useCustom
                        ? op.primary.withOpacity(0.1)
                        : t.inputFill,
                    borderRadius: AppRadius.bsm,
                    border: Border.all(
                      color: _useCustom ? op.primary : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(s.customAmount,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: _useCustom
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: _useCustom ? op.primary : t.sub,
                        )),
                  ),
                ),
              ),

              if (_useCustom) ...[
                const SizedBox(height: 10),
                AppInputField(
                  controller: _customCtrl,
                  hint: s.customAmountHint,
                  prefixIcon: Icons.monetization_on_outlined,
                  keyboardType: TextInputType.number,
                  accentColor: op.primary,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() => _amountError = null),
                ),
              ],

              if (_amountError != null) ErrorRow(text: _amountError!),

              const SizedBox(height: 24),

              // ── Deduction preview ──
              if ((_selectedAmount != null && !_useCustom) ||
                  (_useCustom && int.tryParse(_customCtrl.text) != null)) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: op.primary.withOpacity(0.06),
                    borderRadius: AppRadius.bsm,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s.willDeduct,
                          style: TextStyle(fontSize: 12, color: t.sub)),
                      Text(
                        '${_useCustom ? _customCtrl.text : _selectedAmount} DZD',
                        style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700,
                          color: op.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              PrimaryButton(
                label: s.confirmTopUp,
                color: op.primary,
                colorEnd: op.secondary,
                onTap: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}