import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../l10n/app_strings.dart';

// ─── Operator model ───────────────────────────────────────────────────────────
class _Operator {
  final String id;
  final String name;
  final String taglineKey; // 'mobile' | 'adsl' | '4g'
  final Color primary;
  final Color secondary;
  final String logoAsset;   // path under assets/logos/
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
    id: 'djezzy',
    name: 'Djezzy',
    taglineKey: 'mobile',
    primary: Color(0xFFE8390E),
    secondary: Color(0xFFFF6B3D),
    logoAsset: 'assets/logos/Logo_Djezzy_2015.png',
    logoIsSvg: false,
    services: ['topup'],
  ),
  _Operator(
    id: 'mobilis',
    name: 'Mobilis',
    taglineKey: 'mobile',
    primary: Color(0xFF3FAE2A),
    secondary: Color(0xFF5FD043),
    logoAsset: 'assets/logos/Mobilis.png',
    logoIsSvg: false,
    services: ['topup'],
  ),
  _Operator(
    id: 'ooredoo',
    name: 'Ooredoo',
    taglineKey: 'mobile',
    primary: Color(0xFFED1C24),
    secondary: Color(0xFFFF4D53),
    logoAsset: 'assets/logos/ooredoo.png',
    logoIsSvg: false,
    services: ['topup'],
  ),
  _Operator(
    id: 'idoom_adsl',
    name: 'Idoom ADSL',
    taglineKey: 'adsl',
    primary: Color(0xFF6B21A8),
    secondary: Color(0xFF9333EA),
    logoAsset: 'assets/logos/Idoom_adsl.png',
    logoIsSvg: false,
    services: ['adsl'],
  ),
  _Operator(
    id: 'idoom_4g',
    name: 'Idoom 4G',
    taglineKey: '4g',
    primary: Color(0xFF1D4ED8),
    secondary: Color(0xFF3B82F6),
    logoAsset: 'assets/logos/idoom-4g-seeklogo.png',
    logoIsSvg: false,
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
  // Mock credit — in a real app this comes from your backend
  double _credit = 12500;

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

  void _openOperator(_Operator op) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RechargeSheet(
        operator: op,
        credit: _credit,
        onSuccess: (double amount) {
          setState(() => _credit -= amount);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(S.of(context).rechargeSuccess),
              backgroundColor: const Color(0xFF22C55E),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF111111) : const Color(0xFFF5F7FA);
    final fg = isDark ? Colors.white : const Color(0xFF1A1A2E);
    final sub = isDark ? Colors.grey[500]! : Colors.grey[500]!;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // ── Header ──
              Text(
                s.redeemTitle,
                style: GoogleFonts.dmSans(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: fg,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s.redeemSubtitle,
                style: TextStyle(fontSize: 13, color: sub),
              ),

              const SizedBox(height: 20),

              // ── Credit Balance Card ──
              _CreditBalanceCard(credit: _credit, isDark: isDark),

              const SizedBox(height: 28),

              // ── Section title ──
              Text(
                s.redeemSubtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: sub,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              // ── Operators ──
              ..._operators.map(
                (op) => _OperatorCard(
                  operator: op,
                  isDark: isDark,
                  fg: fg,
                  sub: sub,
                  onTap: () => _openOperator(op),
                ),
              ),

              const SizedBox(height: 16),

              // ── Info banner ──
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF00AEEF).withOpacity(0.07),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: const Color(0xFF00AEEF).withOpacity(0.15)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        color: Color(0xFF00AEEF), size: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        s.redeemInfo,
                        style: TextStyle(
                            fontSize: 12,
                            color: const Color(0xFF00AEEF).withOpacity(0.85),
                            height: 1.5),
                      ),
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00AEEF), Color(0xFF0077B6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00AEEF).withOpacity(isDark ? 0.2 : 0.3),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                S.of(context).availableCredit,
                style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    letterSpacing: 0.3),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet_outlined,
                        color: Colors.white70, size: 12),
                    const SizedBox(width: 5),
                    Text(S.of(context).navRedeem,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: _formatAmount(credit),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.5,
                    height: 1,
                  ),
                ),
                const TextSpan(
                  text: '  DZD',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.flash_on_rounded,
                  color: Colors.white60, size: 13),
              const SizedBox(width: 6),
              Text(
                S.of(context).willDeduct,
                style:
                    TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatAmount(double v) {
    if (v >= 1000) {
      final parts = v.toStringAsFixed(0).split('');
      final result = StringBuffer();
      for (int i = 0; i < parts.length; i++) {
        if (i > 0 && (parts.length - i) % 3 == 0) result.write(',');
        result.write(parts[i]);
      }
      return result.toString();
    }
    return v.toStringAsFixed(0);
  }
}

// ─── Operator Card ────────────────────────────────────────────────────────────
class _OperatorCard extends StatelessWidget {
  final _Operator operator;
  final bool isDark;
  final Color fg, sub;
  final VoidCallback onTap;

  const _OperatorCard({
    required this.operator,
    required this.isDark,
    required this.fg,
    required this.sub,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Operator icon badge
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.all(8),
              child: operator.logoIsSvg
                  ? Image.asset(operator.logoAsset, fit: BoxFit.contain)
                  : Image.asset(operator.logoAsset, fit: BoxFit.contain),
            ),

            const SizedBox(width: 16),

            // Name + tagline
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    operator.name,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: fg),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    operator.taglineKey == 'adsl'
                        ? S.of(context).adslTagline
                        : S.of(context).rechargeMobile,
                    style: TextStyle(fontSize: 12, color: sub),
                  ),
                ],
              ),
            ),

            // Arrow + service chips
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Icon(Icons.arrow_forward_ios_rounded,
                    size: 14, color: sub),
                const SizedBox(height: 6),
                Row(
                  children: operator.services
                      .map(
                        (s) => Container(
                          margin: const EdgeInsets.only(left: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: operator.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            s.toUpperCase(),
                            style: TextStyle(
                              color: operator.primary,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Recharge Bottom Sheet ────────────────────────────────────────────────────
class _RechargeSheet extends StatefulWidget {
  final _Operator operator;
  final double credit;
  final void Function(double amount) onSuccess;

  const _RechargeSheet({
    required this.operator,
    required this.credit,
    required this.onSuccess,
  });

  @override
  State<_RechargeSheet> createState() => _RechargeSheetState();
}

class _RechargeSheetState extends State<_RechargeSheet> {
  final _phoneCtrl = TextEditingController();
  final _customCtrl = TextEditingController();
  int? _selectedAmount;
  bool _useCustom = false;
  String? _phoneError;
  String? _amountError;
  String _serviceType = 'adsl'; // for AT only

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _customCtrl.dispose();
    super.dispose();
  }

  bool _isAT() => widget.operator.id == 'at';

  void _submit() {
    final s = S.of(context);
    setState(() {
      _phoneError = null;
      _amountError = null;
    });

    final phone = _phoneCtrl.text.trim();
    if (!RegExp(r'^0[567]\d{8}$').hasMatch(phone)) {
      setState(() => _phoneError = s.invalidPhone);
      return;
    }

    int? amount = _selectedAmount;
    if (_useCustom) {
      amount = int.tryParse(_customCtrl.text.trim());
    }

    if (amount == null || amount <= 0) {
      setState(() => _amountError = s.selectAmountFirst);
      return;
    }

    if (amount > widget.credit) {
      setState(() => _amountError = s.insufficientCredit);
      return;
    }

    Navigator.pop(context);
    widget.onSuccess(amount.toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final fg = isDark ? Colors.white : const Color(0xFF1A1A2E);
    final sub = isDark ? Colors.grey[500]! : Colors.grey[500]!;
    final inputFill =
        isDark ? const Color(0xFF242424) : const Color(0xFFF9FAFB);
    final borderCol = isDark
        ? Colors.white.withOpacity(0.08)
        : Colors.black.withOpacity(0.08);
    final op = widget.operator;

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: sub.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Operator badge + name
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Image.asset(op.logoAsset, fit: BoxFit.contain),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${s.navRedeem} ${op.name}',
                          style: GoogleFonts.dmSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: fg)),
                      Text(
                        '${s.availableCredit} : ${widget.credit.toStringAsFixed(0)} DZD',
                        style: TextStyle(fontSize: 12, color: sub),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ── AT: Service type selector ──
              if (_isAT()) ...[
                _SheetLabel(text: s.serviceType, sub: sub),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _ServiceTypeChip(
                      label: s.adsl,
                      icon: Icons.router_rounded,
                      selected: _serviceType == 'adsl',
                      color: op.primary,
                      onTap: () => setState(() => _serviceType = 'adsl'),
                    ),
                    const SizedBox(width: 10),
                    _ServiceTypeChip(
                      label: s.mobile4g,
                      icon: Icons.signal_cellular_4_bar_rounded,
                      selected: _serviceType == '4g',
                      color: op.primary,
                      onTap: () => setState(() => _serviceType = '4g'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],

              // ── Phone number ──
              _SheetLabel(text: s.phoneNumber, sub: sub),
              const SizedBox(height: 8),
              _SheetInputField(
                controller: _phoneCtrl,
                hint: s.phoneHint,
                keyboardType: TextInputType.phone,
                icon: Icons.phone_outlined,
                fill: inputFill,
                border: _phoneError != null ? Colors.redAccent : borderCol,
                fg: fg,
                sub: sub,
                accentColor: op.primary,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                onChanged: (_) => setState(() => _phoneError = null),
              ),
              if (_phoneError != null) _ErrorRow(text: _phoneError!),

              const SizedBox(height: 20),

              // ── Quick amounts ──
              _SheetLabel(text: s.selectAmount, sub: sub),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _quickAmounts.map((amt) {
                  final sel = !_useCustom && _selectedAmount == amt;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedAmount = amt;
                      _useCustom = false;
                      _amountError = null;
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: sel
                            ? op.primary.withOpacity(0.12)
                            : inputFill,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: sel ? op.primary : borderCol,
                          width: sel ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        '$amt DZD',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: sel
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: sel ? op.primary : fg,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 12),

              // ── Custom amount ──
              GestureDetector(
                onTap: () => setState(() {
                  _useCustom = !_useCustom;
                  _selectedAmount = null;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: _useCustom ? op.primary.withOpacity(0.07) : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _useCustom ? op.primary.withOpacity(0.4) : borderCol,
                      width: _useCustom ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        size: 14,
                        color: _useCustom ? op.primary : sub,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        s.customAmount,
                        style: TextStyle(
                          fontSize: 13,
                          color: _useCustom ? op.primary : sub,
                          fontWeight: _useCustom ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (_useCustom) ...[
                const SizedBox(height: 10),
                _SheetInputField(
                  controller: _customCtrl,
                  hint: s.customAmountHint,
                  keyboardType: TextInputType.number,
                  icon: Icons.monetization_on_outlined,
                  fill: inputFill,
                  border: borderCol,
                  fg: fg,
                  sub: sub,
                  accentColor: op.primary,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() => _amountError = null),
                ),
              ],

              if (_amountError != null) _ErrorRow(text: _amountError!),

              const SizedBox(height: 24),

              // ── Deduction preview ──
              if ((_selectedAmount != null && !_useCustom) ||
                  (_useCustom &&
                      _customCtrl.text.isNotEmpty &&
                      int.tryParse(_customCtrl.text) != null)) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: op.primary.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s.willDeduct,
                          style: TextStyle(fontSize: 12, color: sub)),
                      Text(
                        '${_useCustom ? _customCtrl.text : _selectedAmount} DZD',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: op.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // ── Confirm button ──
              GestureDetector(
                onTap: _submit,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [op.primary, op.secondary],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: op.primary.withOpacity(0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      s.confirmTopUp,
                      style: GoogleFonts.dmSans(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Service Type Chip ────────────────────────────────────────────────────────
class _ServiceTypeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _ServiceTypeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = isDark ? const Color(0xFF242424) : const Color(0xFFF9FAFB);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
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
              Icon(icon, size: 14, color: selected ? color : Colors.grey),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: selected ? color : Colors.grey,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Sheet Input Field ────────────────────────────────────────────────────────
class _SheetInputField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final IconData icon;
  final Color fill, border, fg, sub, accentColor;
  final List<TextInputFormatter>? inputFormatters;
  final void Function(String)? onChanged;

  const _SheetInputField({
    required this.controller,
    required this.hint,
    required this.keyboardType,
    required this.icon,
    required this.fill,
    required this.border,
    required this.fg,
    required this.sub,
    required this.accentColor,
    this.inputFormatters,
    this.onChanged,
  });

  @override
  State<_SheetInputField> createState() => _SheetInputFieldState();
}

class _SheetInputFieldState extends State<_SheetInputField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: widget.fill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _focused ? widget.accentColor : widget.border,
            width: _focused ? 1.5 : 1,
          ),
        ),
        child: TextField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          onChanged: widget.onChanged,
          style: TextStyle(
              fontSize: 14, color: widget.fg, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(color: widget.sub, fontSize: 14),
            prefixIcon: Icon(widget.icon,
                color: _focused ? widget.accentColor : widget.sub,
                size: 18),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }
}

// ─── Sheet Label ──────────────────────────────────────────────────────────────
class _SheetLabel extends StatelessWidget {
  final String text;
  final Color sub;
  const _SheetLabel({required this.text, required this.sub});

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

// ─── Error Row ────────────────────────────────────────────────────────────────
class _ErrorRow extends StatelessWidget {
  final String text;
  const _ErrorRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 14),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text,
                style:
                    const TextStyle(color: Colors.redAccent, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}