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
    final t      = AppTheme.of(context);
    final isDark = t.isDark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _screens),
        bottomNavigationBar: _AppNavBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          t: t,
          s: s,
        ),
      ),
    );
  }
}

// ─── Bottom Nav Bar ───────────────────────────────────────────────────────────
class _AppNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final AppTheme t;
  final S s;

  const _AppNavBar({
    required this.currentIndex,
    required this.onTap,
    required this.t,
    required this.s,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(top: BorderSide(color: t.borderColor, width: 0.8)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: s.navHome,
                selected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavItem(
                icon: Icons.phone_android_outlined,
                activeIcon: Icons.phone_android_rounded,
                label: s.navImeis,
                selected: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              _NavItem(
                icon: Icons.redeem_outlined,
                activeIcon: Icons.redeem_rounded,
                label: s.navRedeem,
                selected: currentIndex == 2,
                onTap: () => onTap(2),
              ),
              _NavItem(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: s.navProfile,
                selected: currentIndex == 3,
                onTap: () => onTap(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon, activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon, required this.activeIcon,
    required this.label, required this.selected, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.cyanGlow : Colors.transparent,
          borderRadius: AppRadius.bmd,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? activeIcon : icon,
              size: 22,
              color: selected ? AppColors.cyan : t.sub,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? AppColors.cyan : t.sub,
              ),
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
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HomeHeader(t: t, s: s),
              const SizedBox(height: 22),
              _CreditCard(isDark: t.isDark),
              const SizedBox(height: 18),
              _StatsRow(
                confirmed: confirmed,
                pending: pending,
                total: widget.imeis.length,
                s: s,
                t: t,
              ),
              const SizedBox(height: 26),
              _SectionHeader(title: s.recentActivity, trailing: s.seeAll),
              const SizedBox(height: 12),
              ...widget.imeis.take(3).map((e) => ImeiTile(data: e)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Section Header ───────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title, trailing;
  const _SectionHeader({required this.title, required this.trailing});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: t.fg,
                letterSpacing: -0.2)),
        Text(trailing,
            style: const TextStyle(
                fontSize: 12,
                color: AppColors.cyan,
                fontWeight: FontWeight.w500)),
      ],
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
      ],
    );
  }
}

// ─── Credit Card ──────────────────────────────────────────────────────────────
class _CreditCard extends StatelessWidget {
  final bool isDark;
  const _CreditCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0099D6), Color(0xFF005B8E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppRadius.bxl,
        boxShadow: [
          BoxShadow(
            color: AppColors.cyan.withOpacity(isDark ? 0.28 : 0.22),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative circle — top right
          Positioned(
            right: -20, top: -30,
            child: Container(
              width: 110, height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            right: 30, top: 30,
            child: Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),

          // Card content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(s.availableCredit,
                      style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 11,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w500)),
                  _ActiveBadge(label: s.active),
                ],
              ),
              const SizedBox(height: 10),
              const Text.rich(TextSpan(children: [
                TextSpan(
                  text: '12 500',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.5,
                    height: 1,
                  ),
                ),
                TextSpan(
                  text: '  DZD',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ])),
              const SizedBox(height: 18),

              // Bottom row: city + use-credit button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [
                    const Icon(Icons.location_on_outlined,
                        color: Colors.white54, size: 13),
                    const SizedBox(width: 4),
                    Text(s.sellerCity,
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12)),
                  ]),
                  _UseCreditButton(label: s.useCredit),
                ],
              ),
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
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(children: [
        Container(
          width: 6, height: 6,
          decoration: const BoxDecoration(
            color: Color(0xFF34D399), // emerald dot
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500)),
      ]),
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
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Row(children: [
        const Icon(Icons.account_balance_wallet_outlined,
            color: Colors.white, size: 13),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// ─── Stats Row ────────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final int confirmed, pending, total;
  final S s;
  final AppTheme t;

  const _StatsRow({
    required this.confirmed, required this.pending,
    required this.total, required this.s, required this.t,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCard(
          label: s.confirmedLabel,
          value: '$confirmed',
          icon: Icons.check_circle_rounded,
          color: AppColors.green,
          bgColor: AppColors.greenBg,
          t: t,
        ),
        const SizedBox(width: 10),
        _StatCard(
          label: s.pendingLabel,
          value: '$pending',
          icon: Icons.schedule_rounded,
          color: AppColors.amber,
          bgColor: AppColors.amberBg,
          t: t,
        ),
        const SizedBox(width: 10),
        _StatCard(
          label: s.totalLabel,
          value: '$total',
          icon: Icons.phone_android_rounded,
          color: AppColors.cyan,
          bgColor: AppColors.cyanGlow,
          t: t,
        ),
      ],
    );
  }
}

// ─── Stat Card ────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color, bgColor;
  final AppTheme t;

  const _StatCard({
    required this.label, required this.value,
    required this.icon,  required this.color,
    required this.bgColor, required this.t,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: AppRadius.bmd,
          border: Border.all(color: t.borderColor, width: 0.8),
          boxShadow: [t.cardShadow],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: AppRadius.bsm,
              ),
              child: Icon(icon, color: color, size: 17),
            ),
            const SizedBox(height: 10),
            Text(value,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: t.fg,
                    letterSpacing: -0.5)),
            const SizedBox(height: 1),
            Text(label,
                style: TextStyle(fontSize: 11, color: t.sub)),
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

  Color _statusColor(String s) => StatusStyle.color(s);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final t = AppTheme.of(context);

    return Scaffold(
      backgroundColor: t.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        backgroundColor: AppColors.cyan,
        elevation: 0,
        icon: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
        label: Text(s.addImei,
            style: GoogleFonts.dmSans(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13)),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ─────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Text(s.myImeis,
                  style: GoogleFonts.dmSans(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: t.fg,
                      letterSpacing: -0.5)),
            ),
            const SizedBox(height: 14),

            // ── Search ─────────────────────────────────────────────────────
            _ImeiSearchBar(
              controller: _searchCtrl,
              query: _query,
              onChanged: (v) => setState(() => _query = v),
              onClear: () {
                _searchCtrl.clear();
                setState(() => _query = '');
              },
              t: t, s: s,
            ),
            const SizedBox(height: 10),

            // ── Filter chips ───────────────────────────────────────────────
            _FilterChips(
              filter: _filter,
              onSelect: (f) => setState(() => _filter = f),
              statusColor: _statusColor,
              s: s,
            ),
            const SizedBox(height: 10),

            Expanded(
              child: _ImeiList(
                filtered: _filtered,
                imeis: widget.imeis,
                onUpdate: setState,
                t: t,
                s: s,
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
    required this.onChanged, required this.onClear,
    required this.t, required this.s,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: TextStyle(fontSize: 14, color: t.fg),
        decoration: InputDecoration(
          hintText: s.searchImei,
          prefixIcon: Icon(Icons.search_rounded, color: t.sub, size: 20),
          suffixIcon: query.isNotEmpty
              ? GestureDetector(
                  onTap: onClear,
                  child: Icon(Icons.close_rounded, color: t.sub, size: 18),
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: AppRadius.bsm,
            borderSide: BorderSide(color: t.borderColor, width: 0.8),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.bsm,
            borderSide: BorderSide(color: t.borderColor, width: 0.8),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: AppRadius.bsm,
            borderSide: BorderSide(color: AppColors.cyan, width: 1.5),
          ),
          filled: true,
          fillColor: t.inputFill,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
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
                  color: f == 'all' ? AppColors.cyan : statusColor(f),
                ))
            .toList(),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  const _FilterChip({
    required this.label, required this.selected,
    required this.onTap, required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.12) : t.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : t.borderColor,
            width: selected ? 1.2 : 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : t.sub,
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
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: AppColors.cyanGlow,
                borderRadius: AppRadius.bmd,
              ),
              child: const Icon(Icons.phone_android_outlined,
                  size: 28, color: AppColors.cyan),
            ),
            const SizedBox(height: 14),
            Text(s.noImeis,
                style: TextStyle(
                    color: t.fg,
                    fontSize: 15,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text('Try a different search or filter',
                style: TextStyle(color: t.sub, fontSize: 13)),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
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