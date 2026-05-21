import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../l10n/app_strings.dart';
import 'profile_screen.dart';
import 'redeem_screen.dart';
import 'scan_screen.dart';
import 'imei_detail_screen.dart';

// ─── Mock Data ────────────────────────────────────────────────────────────────
// ─── ImeiEntry model ─────────────────────────────────────────────────────────
class ImeiEntry {
  final String imei;
  final String model;
  final String status;
  final String date;
  final String bonus;
  final List<AttachedFile> attachments;

  const ImeiEntry({
    required this.imei,
    required this.model,
    required this.status,
    required this.date,
    required this.bonus,
    this.attachments = const [],
  });

  ImeiEntry copyWithFiles(List<AttachedFile> files) => ImeiEntry(
        imei: imei,
        model: model,
        status: status,
        date: date,
        bonus: bonus,
        attachments: files,
      );

  // Legacy helper to keep existing map-based code working during transition
  Map<String, String> toMap() => {
        'imei': imei,
        'model': model,
        'status': status,
        'date': date,
        'bonus': bonus,
      };
}

// ─── Data Models ──────────────────────────────────────────────────────────────

class AttachedFile {
  final String path;
  final String name;
  final String extension;
  final bool isImage;

  const AttachedFile({
    required this.path,
    required this.name,
    required this.extension,
    required this.isImage,
  });

  factory AttachedFile.image(String path) {
    final name = path.split('/').last;
    final ext = name.contains('.') ? name.split('.').last : 'jpg';
    return AttachedFile(
        path: path,
        name: name,
        extension: ext,
        isImage: true);
  }

  factory AttachedFile.fromPlatform(dynamic f) {
    final path = f.path as String;
    final name = f.name as String;
    final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    final isImage = ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext);
    return AttachedFile(path: path, name: name, extension: ext, isImage: isImage);
  }
}

final _mockImeis = <ImeiEntry>[
  ImeiEntry(imei: '354678901234561', model: 'ZTE Blade V50',  status: 'confirmed', date: '17 mai 2026', bonus: '500'),
  ImeiEntry(imei: '354678901234562', model: 'ZTE Axon 60',    status: 'pending',   date: '17 mai 2026', bonus: '750'),
  ImeiEntry(imei: '354678901234563', model: 'ZTE Blade V50',  status: 'confirmed', date: '16 mai 2026', bonus: '500'),
  ImeiEntry(imei: '354678901234564', model: 'ZTE Nubia Z70',  status: 'rejected',  date: '15 mai 2026', bonus: '1000'),
  ImeiEntry(imei: '354678901234565', model: 'ZTE Axon 60',    status: 'confirmed', date: '14 mai 2026', bonus: '750'),
];

// ─── Root Shell ───────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final List<ImeiEntry> _imeis = List.from(_mockImeis);

  void _addImei(ImeiEntry entry) {
    setState(() => _imeis.insert(0, entry));
  }

  List<Widget> get _screens => [
    _HomeTab(imeis: _imeis),
    _ImeisTab(imeis: _imeis, onAdd: _addImei),
    const RedeemScreen(),
    const ProfileScreen(),
  ];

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

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (i) => setState(() => _currentIndex = i),
          elevation: 0,
          backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          indicatorColor: const Color(0xFF00AEEF).withOpacity(0.15),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon:
                  const Icon(Icons.home_rounded, color: Color(0xFF00AEEF)),
              label: s.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.phone_android_outlined),
              selectedIcon: const Icon(Icons.phone_android_rounded,
                  color: Color(0xFF00AEEF)),
              label: s.navImeis,
            ),
            NavigationDestination(
              icon: const Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: const Icon(Icons.account_balance_wallet_rounded,
                  color: Color(0xFF00AEEF)),
              label: s.navRedeem,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: const Icon(Icons.person_rounded,
                  color: Color(0xFF00AEEF)),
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
    languageNotifier.addListener(_onLang);
  }

  void _onLang() => setState(() {});

  @override
  void dispose() {
    languageNotifier.removeListener(_onLang);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF111111) : const Color(0xFFF5F7FA);
    final card = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final fg = isDark ? Colors.white : const Color(0xFF1A1A2E);
    final sub = isDark ? Colors.grey[500]! : Colors.grey[500]!;

    final confirmed =
        widget.imeis.where((e) => e.status == 'confirmed').length;
    final pending = widget.imeis.where((e) => e.status == 'pending').length;

    return Scaffold(
      backgroundColor: bg,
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
                      Text(s.greeting,
                          style: TextStyle(fontSize: 13, color: sub)),
                      const SizedBox(height: 2),
                      Text(
                        s.sellerDisplayName,
                        style: GoogleFonts.dmSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: fg),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      // Avatar
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF00AEEF).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color:
                                const Color(0xFF00AEEF).withOpacity(0.2),
                          ),
                        ),
                        child: const Center(
                          child: Text('SN',
                              style: TextStyle(
                                  color: Color(0xFF00AEEF),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ── Credit Card ──
              _CreditCard(isDark: isDark),

              const SizedBox(height: 20),

              // ── Stats ──
              Row(
                children: [
                  _StatCard(
                    label: s.confirmedLabel,
                    value: '$confirmed',
                    icon: Icons.check_circle_outline_rounded,
                    color: const Color(0xFF22C55E),
                    card: card,
                    fg: fg,
                    sub: sub,
                  ),
                  const SizedBox(width: 10),
                  _StatCard(
                    label: s.pendingLabel,
                    value: '$pending',
                    icon: Icons.schedule_rounded,
                    color: const Color(0xFFF59E0B),
                    card: card,
                    fg: fg,
                    sub: sub,
                  ),
                  const SizedBox(width: 10),
                  _StatCard(
                    label: s.totalLabel,
                    value: '${widget.imeis.length}',
                    icon: Icons.phone_android_rounded,
                    color: const Color(0xFF00AEEF),
                    card: card,
                    fg: fg,
                    sub: sub,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ── Recent activity ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(s.recentActivity,
                      style: GoogleFonts.dmSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: fg)),
                  Text(s.seeAll,
                      style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF00AEEF),
                          fontWeight: FontWeight.w500)),
                ],
              ),
              const SizedBox(height: 12),
              ...widget.imeis
                  .take(3)
                  .map((e) => ImeiTile(data: e, card: card, fg: fg, sub: sub)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Credit Card Widget ───────────────────────────────────────────────────────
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
          colors: [Color(0xFF00AEEF), Color(0xFF0077B6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00AEEF)
                .withOpacity(isDark ? 0.25 : 0.3),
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
                s.availableCredit,
                style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    letterSpacing: 0.3),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.circle,
                        color: Colors.greenAccent, size: 7),
                    const SizedBox(width: 5),
                    Text(
                      s.active,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text.rich(
            TextSpan(children: [
              TextSpan(
                text: '12 500',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.5,
                    height: 1),
              ),
              TextSpan(
                text: '  DZD',
                style: TextStyle(
                    color: Colors.white60,
                    fontSize: 16,
                    fontWeight: FontWeight.w500),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.storefront_outlined,
                      color: Colors.white60, size: 13),
                  const SizedBox(width: 6),
                  Text(
                    S.of(context).sellerCity,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet_outlined,
                        color: Colors.white, size: 13),
                    const SizedBox(width: 5),
                    Text(
                      s.useCredit,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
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

// ─── Language Toggle ──────────────────────────────────────────────────────────
class _LangToggle extends StatelessWidget {
  final bool isDark;
  const _LangToggle({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => languageNotifier.toggle(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.07)
              : Colors.black.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.black.withOpacity(0.07)),
        ),
        child: Text(
          languageNotifier.isAr ? 'FR' : 'ع',
          style: TextStyle(
              color: isDark ? Colors.white70 : Colors.black54,
              fontWeight: FontWeight.w700,
              fontSize: 12),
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
    languageNotifier.addListener(_onLang);
  }

  void _onLang() => setState(() {});

  @override
  void dispose() {
    languageNotifier.removeListener(_onLang);
    _searchCtrl.dispose();
    super.dispose();
  }

  List<ImeiEntry> get _filtered {
    return widget.imeis.where((e) {
      final matchFilter = _filter == 'all' || e.status == _filter;
      final matchQuery = _query.isEmpty ||
          e.imei.contains(_query) ||
          e.model.toLowerCase().contains(_query.toLowerCase());
      return matchFilter && matchQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF111111) : const Color(0xFFF5F7FA);
    final card = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final fg = isDark ? Colors.white : const Color(0xFF1A1A2E);
    final sub = isDark ? Colors.grey[500]! : Colors.grey[500]!;
    final inputFill = isDark ? const Color(0xFF1A1A1A) : Colors.white;

    return Scaffold(
      backgroundColor: bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context, isDark, fg, sub),
        backgroundColor: const Color(0xFF00AEEF),
        elevation: 4,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          s.addImei,
          style: GoogleFonts.dmSans(
              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Text(s.myImeis,
                  style: GoogleFonts.dmSans(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: fg,
                      letterSpacing: -0.5)),
            ),
            const SizedBox(height: 16),

            // Search
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: inputFill,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.07)
                        : Colors.black.withOpacity(0.07),
                  ),
                ),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v),
                  style: TextStyle(fontSize: 14, color: fg),
                  decoration: InputDecoration(
                    hintText: s.searchImei,
                    hintStyle: TextStyle(color: sub, fontSize: 14),
                    prefixIcon:
                        Icon(Icons.search_rounded, color: sub, size: 20),
                    suffixIcon: _query.isNotEmpty
                        ? GestureDetector(
                            onTap: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                            child: Icon(Icons.close_rounded,
                                color: sub, size: 18),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Filter chips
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

            // List
            Expanded(
              child: _filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.phone_android_outlined,
                              size: 48, color: sub),
                          const SizedBox(height: 12),
                          Text(s.noImeis,
                              style: TextStyle(color: sub, fontSize: 14)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) => ImeiTile(
                        data: _filtered[i],
                        card: card,
                        fg: fg,
                        sub: sub,
                        onUpdate: (updated) {
                          final idx = widget.imeis.indexOf(_filtered[i]);
                          if (idx != -1) {
                            setState(() => widget.imeis[idx] = updated);
                          }
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddSheet(
      BuildContext context, bool isDark, Color fg, Color sub) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddImeiSheet(
        isDark: isDark,
        fg: fg,
        sub: sub,
        onAdd: widget.onAdd,
      ),
    );
  }

  Color _statusColor(String s) => switch (s) {
        'confirmed' => const Color(0xFF22C55E),
        'pending' => const Color(0xFFF59E0B),
        'rejected' => Colors.red,
        _ => const Color(0xFF00AEEF),
      };
}

// ─── Add IMEI Sheet ───────────────────────────────────────────────────────────
class _AddImeiSheet extends StatefulWidget {
  final bool isDark;
  final Color fg, sub;
  final void Function(ImeiEntry) onAdd;
  const _AddImeiSheet(
      {required this.isDark, required this.fg, required this.sub, required this.onAdd});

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
    final dateStr = '${now.day} ${_monthName(now.month)} ${now.year}';
    final entry = ImeiEntry(
      imei: v,
      model: 'ZTE Device',
      status: 'pending',
      date: dateStr,
      bonus: '0',
    );
    widget.onAdd(entry);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${s.imeiSuccess} ($v)'),
        backgroundColor: const Color(0xFF22C55E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  String _monthName(int m) => const [
    '', 'jan', 'fév', 'mar', 'avr', 'mai', 'juin',
    'juil', 'août', 'sep', 'oct', 'nov', 'déc'
  ][m];

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final card = widget.isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final inputFill =
        widget.isDark ? const Color(0xFF222222) : const Color(0xFFF9FAFB);
    final borderCol = widget.isDark
        ? Colors.white.withOpacity(0.08)
        : Colors.black.withOpacity(0.08);

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: widget.sub.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text(s.addImeiTitle,
                style: GoogleFonts.dmSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: widget.fg)),
            const SizedBox(height: 4),
            Text(s.addImeiSubtitle,
                style: TextStyle(fontSize: 13, color: widget.sub)),

            const SizedBox(height: 24),

            // IMEI input
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                color: inputFill,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: _error != null ? Colors.redAccent : borderCol),
              ),
              child: TextField(
                controller: _imeiCtrl,
                keyboardType: TextInputType.number,
                maxLength: 15,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => setState(() => _error = null),
                style: TextStyle(
                    fontSize: 16,
                    color: widget.fg,
                    fontFamily: 'monospace',
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: '000000000000000',
                  hintStyle: TextStyle(
                      color: widget.sub,
                      fontFamily: 'monospace',
                      letterSpacing: 1.5,
                      fontSize: 16),
                  prefixIcon: const Icon(Icons.phone_android_outlined,
                      color: Color(0xFF00AEEF), size: 20),
                  counterText: '',
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),

            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.redAccent, size: 14),
                    const SizedBox(width: 6),
                    Text(_error!,
                        style: const TextStyle(
                            color: Colors.redAccent, fontSize: 12)),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // Scan button
            GestureDetector(
              onTap: () async {
                FocusScope.of(context).unfocus();
                final imei = await ScanScreen.push(context);
                if (imei != null && mounted) {
                  setState(() {
                    _imeiCtrl.text = imei;
                    _error = null;
                  });
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF00AEEF).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: const Color(0xFF00AEEF).withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.qr_code_scanner_rounded,
                        color: Color(0xFF00AEEF), size: 18),
                    const SizedBox(width: 8),
                    Text(s.scanBarcode,
                        style: const TextStyle(
                            color: Color(0xFF00AEEF),
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Submit
            GestureDetector(
              onTap: _submit,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF00AEEF),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00AEEF).withOpacity(0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    s.submitImei,
                    style: GoogleFonts.dmSans(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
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
    required this.label,
    required this.selected,
    required this.onTap,
    required this.color,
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

// ─── Stat Card ────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color, card, fg, sub;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.card,
    required this.fg,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04), blurRadius: 10),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(height: 10),
            Text(value,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: fg,
                    letterSpacing: -0.5)),
            Text(label, style: TextStyle(fontSize: 11, color: sub)),
          ],
        ),
      ),
    );
  }
}

// ─── IMEI Tile ────────────────────────────────────────────────────────────────
class ImeiTile extends StatelessWidget {
  final ImeiEntry data;
  final Color card, fg, sub;
  final void Function(ImeiEntry updated)? onUpdate;

  const ImeiTile({
    super.key,
    required this.data,
    required this.card,
    required this.fg,
    required this.sub,
    this.onUpdate,
  });

  Color _statusColor(String s) => switch (s) {
        'confirmed' => const Color(0xFF22C55E),
        'pending' => const Color(0xFFF59E0B),
        'rejected' => Colors.red,
        _ => Colors.grey,
      };

  IconData _statusIcon(String s) => switch (s) {
        'confirmed' => Icons.check_circle_rounded,
        'pending' => Icons.schedule_rounded,
        'rejected' => Icons.cancel_rounded,
        _ => Icons.help_outline_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final status = data.status;
    final color = _statusColor(status);
    final bonus = data.bonus;

    return GestureDetector(
      onTap: onUpdate == null ? null : () {
        ImeiDetailScreen.push(
          context,
          entry: data,
          onUpdate: onUpdate!,
        );
      },
      child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03), blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_statusIcon(status), color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.model,
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: fg)),
                const SizedBox(height: 3),
                Text(data.imei,
                    style: TextStyle(
                        fontSize: 11,
                        color: sub,
                        fontFamily: 'monospace',
                        letterSpacing: 0.8)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  s.statusLabel(status),
                  style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 4),
              if (bonus != null && status == 'confirmed')
                Text(
                  '+$bonus DZD',
                  style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF22C55E),
                      fontWeight: FontWeight.w700),
                ),
              const SizedBox(height: 2),
              Text(S.of(context).formatMockDate(data.date),
                  style: TextStyle(fontSize: 10, color: sub)),
            ],
          ),
        ],
      ),
    ));
  }
}