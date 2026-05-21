import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_theme.dart';
import '../l10n/app_strings.dart';
import '../models/imei_entry.dart';
import '../widgets/app_widgets.dart';
import '../widgets/imei_tile.dart';
import 'imei_detail_screen.dart';
import 'profile_screen.dart';
import 'redeem_screen.dart';
import 'scan_screen.dart';

// ─── Root Shell ───────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final List<ImeiEntry> _imeis = List.from(mockImeis);

  void _addImei(ImeiEntry entry) => setState(() => _imeis.insert(0, entry));

  List<Widget> get _screens => [
        _HomeTab(imeis: _imeis),
        _ImeisTab(imeis: _imeis, onAdd: _addImei),
        const RedeemScreen(),
        const ProfileScreen(),
      ];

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

  @override
  Widget build(BuildContext context) {
    final s      = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _screens),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (i) => setState(() => _currentIndex = i),
          elevation: 0,
          backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          indicatorColor: AppColors.cyan.withOpacity(0.15),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded, color: AppColors.cyan),
              label: s.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.phone_android_outlined),
              selectedIcon: const Icon(Icons.phone_android_rounded, color: AppColors.cyan),
              label: s.navImeis,
            ),
            NavigationDestination(
              icon: const Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: const Icon(Icons.account_balance_wallet_rounded, color: AppColors.cyan),
              label: s.navRedeem,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: const Icon(Icons.person_rounded, color: AppColors.cyan),
              label: s.navProfile,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Home Tab ─────────────────────────────────────────────────────────────────
class _HomeTab extends StatefulWidget {
  final List<ImeiEntry> imeis;
  const _HomeTab({required this.imeis});
  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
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

  @override
  Widget build(BuildContext context) {
    final s    = S.of(context);
    final t    = AppTheme.of(context);
    final confirmed = widget.imeis.where((e) => e.status == 'confirmed').length;
    final pending   = widget.imeis.where((e) => e.status == 'pending').length;

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // ── Header row ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.greeting, style: TextStyle(fontSize: 13, color: t.sub)),
                      const SizedBox(height: 2),
                      Text(s.sellerDisplayName,
                          style: GoogleFonts.dmSans(
                              fontSize: 22, fontWeight: FontWeight.w700, color: t.fg)),
                    ],
                  ),
                  Row(
                    children: [
                      // Avatar
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.cyan.withOpacity(0.12),
                          borderRadius: AppRadius.bsm,
                          border: Border.all(color: AppColors.cyan.withOpacity(0.2)),
                        ),
                        child: const Center(
                          child: Text('SN',
                              style: TextStyle(
                                  color: AppColors.cyan,
                                  fontWeight: FontWeight.w700, fontSize: 14)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),
              _CreditCard(isDark: t.isDark),
              const SizedBox(height: 20),

              // ── Stats row ──
              Row(
                children: [
                  _StatCard(label: s.confirmedLabel, value: '$confirmed',
                      icon: Icons.check_circle_outline_rounded, color: AppColors.green),
                  const SizedBox(width: 10),
                  _StatCard(label: s.pendingLabel, value: '$pending',
                      icon: Icons.schedule_rounded, color: AppColors.amber),
                  const SizedBox(width: 10),
                  _StatCard(label: s.totalLabel, value: '${widget.imeis.length}',
                      icon: Icons.phone_android_rounded, color: AppColors.cyan),
                ],
              ),

              const SizedBox(height: 28),
              SectionHeader(title: s.recentActivity, trailing: s.seeAll),
              const SizedBox(height: 12),
              ...widget.imeis.take(3).map((e) => ImeiTile(data: e)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Credit Card ─────────────────────────────────────────────────────────────
class _CreditCard extends StatelessWidget {
  final bool isDark;
  const _CreditCard({required this.isDark});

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
            color: AppColors.cyan.withOpacity(isDark ? 0.25 : 0.3),
            blurRadius: 24, offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(s.availableCredit,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 12, letterSpacing: 0.3)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.circle, color: Colors.greenAccent, size: 7),
                    const SizedBox(width: 5),
                    Text(s.active,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text.rich(TextSpan(children: [
            TextSpan(
              text: '12 500',
              style: TextStyle(
                  color: Colors.white, fontSize: 38,
                  fontWeight: FontWeight.w800, letterSpacing: -1.5, height: 1),
            ),
            TextSpan(
              text: '  DZD',
              style: TextStyle(
                  color: Colors.white60, fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ])),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.storefront_outlined, color: Colors.white60, size: 13),
                  const SizedBox(width: 6),
                  Text(S.of(context).sellerCity,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.7), fontSize: 12)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet_outlined,
                        color: Colors.white, size: 13),
                    const SizedBox(width: 5),
                    Text(s.useCredit,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Stat Card ───────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label, required this.value,
    required this.icon,  required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: AppRadius.bmd,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: AppRadius.bsm,
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(height: 10),
            Text(value,
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800,
                    color: t.fg, letterSpacing: -0.5)),
            Text(label, style: TextStyle(fontSize: 11, color: t.sub)),
          ],
        ),
      ),
    );
  }
}

// ─── IMEIs Tab ────────────────────────────────────────────────────────────────
class _ImeisTab extends StatefulWidget {
  final List<ImeiEntry> imeis;
  final void Function(ImeiEntry) onAdd;
  const _ImeisTab({required this.imeis, required this.onAdd});
  @override
  State<_ImeisTab> createState() => _ImeisTabState();
}

class _ImeisTabState extends State<_ImeisTab> {
  String _filter = 'all';
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    languageNotifier.addListener(_rebuild);
  }
  void _rebuild() => setState(() {});
  @override
  void dispose() {
    languageNotifier.removeListener(_rebuild);
    _searchCtrl.dispose();
    super.dispose();
  }

  List<ImeiEntry> get _filtered => widget.imeis.where((e) {
        final matchFilter = _filter == 'all' || e.status == _filter;
        final matchQuery  = _query.isEmpty ||
            e.imei.contains(_query) ||
            e.model.toLowerCase().contains(_query.toLowerCase());
        return matchFilter && matchQuery;
      }).toList();

  Color _statusColor(String s) => switch (s) {
        'confirmed' => AppColors.green,
        'pending'   => AppColors.amber,
        'rejected'  => AppColors.red,
        _           => AppColors.cyan,
      };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final t = AppTheme.of(context);

    return Scaffold(
      backgroundColor: t.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        backgroundColor: AppColors.cyan,
        elevation: 4,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(s.addImei,
            style: GoogleFonts.dmSans(
                color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Text(s.myImeis,
                  style: GoogleFonts.dmSans(
                      fontSize: 26, fontWeight: FontWeight.w800,
                      color: t.fg, letterSpacing: -0.5)),
            ),
            const SizedBox(height: 16),

            // ── Search ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: t.inputFill,
                  borderRadius: AppRadius.bsm,
                  border: Border.all(color: t.borderColor),
                ),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v),
                  style: TextStyle(fontSize: 14, color: t.fg),
                  decoration: InputDecoration(
                    hintText: s.searchImei,
                    hintStyle: TextStyle(color: t.sub, fontSize: 14),
                    prefixIcon: Icon(Icons.search_rounded, color: t.sub, size: 20),
                    suffixIcon: _query.isNotEmpty
                        ? GestureDetector(
                            onTap: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                            child: Icon(Icons.close_rounded, color: t.sub, size: 18),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Filter chips ──
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: ['all', 'confirmed', 'pending', 'rejected']
                    .map((f) => _FilterChip(
                          label: f == 'all' ? s.allFilter : s.statusLabel(f),
                          selected: _filter == f,
                          onTap: () => setState(() => _filter = f),
                          color: _statusColor(f),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 12),

            // ── List ──
            Expanded(
              child: _filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.phone_android_outlined, size: 48, color: t.sub),
                          const SizedBox(height: 12),
                          Text(s.noImeis,
                              style: TextStyle(color: t.sub, fontSize: 14)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) => ImeiTile(
                        data: _filtered[i],
                        onUpdate: (updated) {
                          final idx = widget.imeis.indexOf(_filtered[i]);
                          if (idx != -1) setState(() => widget.imeis[idx] = updated);
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddImeiSheet(onAdd: widget.onAdd),
    );
  }
}

// ─── Filter Chip ──────────────────────────────────────────────────────────────
class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  const _FilterChip({
    required this.label, required this.selected,
    required this.onTap,  required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : Colors.grey.withOpacity(0.3),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : Colors.grey,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

// ─── Add IMEI Sheet ───────────────────────────────────────────────────────────
class _AddImeiSheet extends StatefulWidget {
  final void Function(ImeiEntry) onAdd;
  const _AddImeiSheet({required this.onAdd});
  @override
  State<_AddImeiSheet> createState() => _AddImeiSheetState();
}

class _AddImeiSheetState extends State<_AddImeiSheet> {
  final _imeiCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _imeiCtrl.dispose();
    super.dispose();
  }

  bool _validate(String v) => RegExp(r'^\d{15}$').hasMatch(v);

  void _submit() {
    final s = S.of(context);
    final v = _imeiCtrl.text.trim();
    if (!_validate(v)) {
      setState(() => _error = s.imeiInvalid);
      return;
    }
    final now = DateTime.now();
    final dateStr = '${now.day} ${_monthFr(now.month)} ${now.year}';
    widget.onAdd(ImeiEntry(
        imei: v, model: 'ZTE Device',
        status: 'pending', date: dateStr, bonus: '0'));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${s.imeiSuccess} ($v)'),
      backgroundColor: AppColors.green,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.bsm),
    ));
  }

  String _monthFr(int m) => const [
        '', 'jan', 'fév', 'mar', 'avr', 'mai', 'juin',
        'juil', 'août', 'sep', 'oct', 'nov', 'déc'
      ][m];

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final t = AppTheme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHandle(),
            const SizedBox(height: 20),
            Text(s.addImeiTitle,
                style: GoogleFonts.dmSans(
                    fontSize: 20, fontWeight: FontWeight.w800, color: t.fg)),
            const SizedBox(height: 4),
            Text(s.addImeiSubtitle,
                style: TextStyle(fontSize: 13, color: t.sub)),
            const SizedBox(height: 24),

            // IMEI input
            AppInputField(
              controller: _imeiCtrl,
              hint: '000000000000000',
              prefixIcon: Icons.phone_android_outlined,
              keyboardType: TextInputType.number,
              maxLength: 15,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() => _error = null),
              hasError: _error != null,
            ),
            if (_error != null) ErrorRow(text: _error!),

            const SizedBox(height: 16),

            OutlineButton(
              label: s.scanBarcode,
              icon: Icons.qr_code_scanner_rounded,
              onTap: () async {
                FocusScope.of(context).unfocus();
                final imei = await ScanScreen.push(context);
                if (imei != null && mounted) {
                  setState(() { _imeiCtrl.text = imei; _error = null; });
                }
              },
            ),

            const SizedBox(height: 10),
            PrimaryButton(label: s.submitImei, onTap: _submit),
          ],
        ),
      ),
    );
  }
}