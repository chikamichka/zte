import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_theme.dart';
import '../l10n/app_strings.dart';
import '../models/imei_entry.dart';
import '../widgets/app_widgets.dart';
import '../widgets/imei_tile.dart';
import 'add_imei_sheet.dart';
import 'profile_screen.dart';
import 'redeem_screen.dart';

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
    final s         = S.of(context);
    final t         = AppTheme.of(context);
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
              _HomeHeader(t: t, s: s),
              const SizedBox(height: 24),
              _CreditCard(isDark: t.isDark),
              const SizedBox(height: 20),
              _StatsRow(
                confirmed: confirmed,
                pending: pending,
                total: widget.imeis.length,
                s: s,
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

// ─── Home Header ──────────────────────────────────────────────────────────────
class _HomeHeader extends StatelessWidget {
  final AppTheme t;
  final S s;
  const _HomeHeader({required this.t, required this.s});

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}

// ─── Stats Row ────────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final int confirmed, pending, total;
  final S s;
  const _StatsRow({
    required this.confirmed, required this.pending,
    required this.total, required this.s,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCard(label: s.confirmedLabel, value: '$confirmed',
            icon: Icons.check_circle_outline_rounded, color: AppColors.green),
        const SizedBox(width: 10),
        _StatCard(label: s.pendingLabel, value: '$pending',
            icon: Icons.schedule_rounded, color: AppColors.amber),
        const SizedBox(width: 10),
        _StatCard(label: s.totalLabel, value: '$total',
            icon: Icons.phone_android_rounded, color: AppColors.cyan),
      ],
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
              _ActiveBadge(label: s.active),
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
                  const Icon(Icons.storefront_outlined,
                      color: Colors.white60, size: 13),
                  const SizedBox(width: 6),
                  Text(s.sellerCity,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.7), fontSize: 12)),
                ],
              ),
              _UseCreditButton(label: s.useCredit),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActiveBadge extends StatelessWidget {
  final String label;
  const _ActiveBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.circle, color: Colors.greenAccent, size: 7),
          const SizedBox(width: 5),
          Text(label,
              style: const TextStyle(
                  color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _UseCreditButton extends StatelessWidget {
  final String label;
  const _UseCreditButton({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Text(label,
              style: const TextStyle(
                  color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ─── Stat Card ────────────────────────────────────────────────────────────────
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
            _ImeiSearchBar(
              controller: _searchCtrl,
              query: _query,
              onChanged: (v) => setState(() => _query = v),
              onClear: () { _searchCtrl.clear(); setState(() => _query = ''); },
              t: t, s: s,
            ),
            const SizedBox(height: 12),
            _FilterChips(
              filter: _filter,
              onSelect: (f) => setState(() => _filter = f),
              statusColor: _statusColor,
              s: s,
            ),
            const SizedBox(height: 12),
            Expanded(child: _ImeiList(filtered: _filtered, imeis: widget.imeis,
                onUpdate: setState, t: t, s: s)),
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
      builder: (_) => AddImeiSheet(onAdd: widget.onAdd),
    );
  }
}

// ─── IMEI Search Bar ──────────────────────────────────────────────────────────
class _ImeiSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final AppTheme t;
  final S s;

  const _ImeiSearchBar({
    required this.controller, required this.query,
    required this.onChanged,  required this.onClear,
    required this.t, required this.s,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: t.inputFill,
          borderRadius: AppRadius.bsm,
          border: Border.all(color: t.borderColor),
        ),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          style: TextStyle(fontSize: 14, color: t.fg),
          decoration: InputDecoration(
            hintText: s.searchImei,
            hintStyle: TextStyle(color: t.sub, fontSize: 14),
            prefixIcon: Icon(Icons.search_rounded, color: t.sub, size: 20),
            suffixIcon: query.isNotEmpty
                ? GestureDetector(
                    onTap: onClear,
                    child: Icon(Icons.close_rounded, color: t.sub, size: 18),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }
}

// ─── Filter Chips ─────────────────────────────────────────────────────────────
class _FilterChips extends StatelessWidget {
  final String filter;
  final ValueChanged<String> onSelect;
  final Color Function(String) statusColor;
  final S s;

  const _FilterChips({
    required this.filter, required this.onSelect,
    required this.statusColor, required this.s,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: ['all', 'confirmed', 'pending', 'rejected']
            .map((f) => _FilterChip(
                  label: f == 'all' ? s.allFilter : s.statusLabel(f),
                  selected: filter == f,
                  onTap: () => onSelect(f),
                  color: statusColor(f),
                ))
            .toList(),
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

// ─── IMEI List ────────────────────────────────────────────────────────────────
class _ImeiList extends StatelessWidget {
  final List<ImeiEntry> filtered;
  final List<ImeiEntry> imeis;
  final void Function(void Function()) onUpdate;
  final AppTheme t;
  final S s;

  const _ImeiList({
    required this.filtered, required this.imeis,
    required this.onUpdate, required this.t, required this.s,
  });

  @override
  Widget build(BuildContext context) {
    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.phone_android_outlined, size: 48, color: t.sub),
            const SizedBox(height: 12),
            Text(s.noImeis, style: TextStyle(color: t.sub, fontSize: 14)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      itemCount: filtered.length,
      itemBuilder: (_, i) => ImeiTile(
        data: filtered[i],
        onUpdate: (updated) {
          final idx = imeis.indexOf(filtered[i]);
          if (idx != -1) onUpdate(() => imeis[idx] = updated);
        },
      ),
    );
  }
}