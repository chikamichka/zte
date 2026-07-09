import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/app_theme.dart';
import '../../../l10n/app_strings.dart';
import '../models/imei_entry.dart';
import '../../../services/auth_service.dart';
import '../widgets/credit_card_widget.dart';
import '../widgets/imei_tile.dart';
import 'add_imei_sheet.dart';
import 'profile_screen.dart';
import 'redeem_screen.dart';
import 'bonus_history_screen.dart';
import '../../../screens/main_shell_screen.dart';

// ─── Root Shell ───────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final _authService = AuthService();

  List<ImeiEntry> _imeis = [];
  bool _loading = true;
  String? _error;
  String? _wilaya;

  // The balance now lives on the server (Odoo tracks redemptions via
  // zte.pdv.redemption), so this is just a local cache of the last fetch —
  // never mutated directly, always replaced by what the backend returns.
  double _credit = 0;

  Future<void> _loadBalance() async {
    try {
      final balance = await _authService.getBalance();
      if (!mounted) return;
      setState(() => _credit = balance.balance);
    } catch (e) {
      // Don't crash the screen over a balance hiccup, but DO surface it —
      // silently swallowing this made a real backend issue invisible.
      debugPrint('⚠️ Balance fetch failed: $e');
    }
  }

  void _onBalanceUpdated(double newBalance) {
    setState(() => _credit = newBalance);
  }

  Future<void> _loadImeis() async {
    setState(() { _loading = true; _error = null; });
    try {
      final raw = await _authService.getImeis();
      final entries = raw.map(ImeiEntry.fromJson).toList();
      if (!mounted) return;
      setState(() { _imeis = entries; _loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
    _loadBalance();
  }

  Future<void> _loadWilaya() async {
    final user = await _authService.getStoredUser();
    if (!mounted) return;
    setState(() => _wilaya = user?.wilaya);
  }

  void _addImei(ImeiEntry entry) => setState(() => _imeis.insert(0, entry));

  /// Leaves the ZTE service and returns to the services picker — the user
  /// stays logged in, this just unwinds the route ServicesScreen pushed to
  /// get here. Falls back to a fresh push if there's somehow nothing to
  /// pop back to (e.g. a deep link straight into this screen).
  void _handleExitService() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      nav.pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, a, __) => const MainShellScreen(),
          transitionsBuilder: (_, a, __, child) =>
              FadeTransition(opacity: a, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    }
  }

  List<Widget> get _screens => [
        _HomeTab(
          imeis: _imeis,
          loading: _loading,
          credit: _credit,
          wilaya: _wilaya,
          onRefresh: _loadImeis,
          onNavigateToTab: (i) => setState(() => _currentIndex = i),
          onExit: _handleExitService,
        ),
        _ImeisTab(
          imeis: _imeis,
          onAdd: _addImei,
          loading: _loading,
          error: _error,
          onRefresh: _loadImeis,
          onExit: _handleExitService,
        ),
        RedeemScreen(
          credit: _credit,
          onBalanceUpdated: _onBalanceUpdated,
          onExit: _handleExitService,
        ),
        ProfileScreen(onExit: _handleExitService),
      ];

  @override
  void initState() {
    super.initState();
    languageNotifier.addListener(_rebuild);
    _loadImeis();
    _loadWilaya();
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
          onTap: (i) {
            setState(() => _currentIndex = i);
            // Cheap enough to just refresh on every tab switch: this is
            // what catches "I activated it in Odoo, let me check the app"
            // without the person needing to know a pull-to-refresh exists.
            _loadImeis();
          },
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
            children: [
              Expanded(
                child: _NavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: s.navHome,
                  selected: currentIndex == 0,
                  onTap: () => onTap(0),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.phone_android_outlined,
                  activeIcon: Icons.phone_android_rounded,
                  label: s.navImeis,
                  selected: currentIndex == 1,
                  onTap: () => onTap(1),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.redeem_outlined,
                  activeIcon: Icons.redeem_rounded,
                  label: s.navRedeem,
                  selected: currentIndex == 2,
                  onTap: () => onTap(2),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.storefront_outlined,
                  activeIcon: Icons.storefront_rounded,
                  label: 'Boutique',
                  selected: currentIndex == 3,
                  onTap: () => onTap(3),
                ),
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
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.cyanGlow : Colors.transparent,
          borderRadius: AppRadius.bmd,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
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
  final bool loading;
  final double credit;
  final String? wilaya;
  final Future<void> Function() onRefresh;
  final ValueChanged<int> onNavigateToTab;
  final VoidCallback onExit;
  const _HomeTab({
    required this.imeis,
    required this.loading,
    required this.credit,
    required this.wilaya,
    required this.onRefresh,
    required this.onNavigateToTab,
    required this.onExit,
  });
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
    final s = S.of(context);
    final t = AppTheme.of(context);

    if (widget.loading && widget.imeis.isEmpty) {
      return Scaffold(
        backgroundColor: t.bg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final confirmed = widget.imeis.where((e) => e.status == 'confirmed').length;
    final pending   = widget.imeis.where((e) => e.status == 'pending').length;

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: widget.onRefresh,
          color: AppColors.cyan,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HomeHeader(t: t, s: s, onExit: widget.onExit),
                const SizedBox(height: 22),
                CreditCard(
                  credit: widget.credit,
                  isDark: t.isDark,
                  wilaya: widget.wilaya,
                  onUsePressed: () => widget.onNavigateToTab(2),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BonusHistoryScreen()),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Historique',
                          style: TextStyle(
                            color: AppColors.cyan,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(Icons.chevron_right_rounded, color: AppColors.cyan, size: 16),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _StatsRow(
                  confirmed: confirmed,
                  pending: pending,
                  total: widget.imeis.length,
                  s: s,
                  t: t,
                ),
                const SizedBox(height: 26),
                _SectionHeader(
                  title: s.recentActivity,
                  trailing: s.seeAll,
                  onTrailingTap: () => widget.onNavigateToTab(1),
                ),
                const SizedBox(height: 12),
                if (widget.imeis.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(s.noImeis,
                        style: TextStyle(color: t.sub, fontSize: 13)),
                  )
                else
                  ...widget.imeis.take(3).map((e) => ImeiTile(data: e)),
              ],
            ),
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
  final VoidCallback onExit;
  const _HomeHeader({required this.t, required this.s, required this.onExit});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Accueil',
          style: GoogleFonts.dmSans(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: t.fg,
            letterSpacing: -0.4,
          ),
        ),
        _ExitIconButton(color: t.fg, onTap: onExit),
      ],
    );
  }
}

// ─── Shared Exit Icon Button ──────────────────────────────────────────────────
/// Small circular "leave the ZTE service" button, meant to sit on the same
/// line as a screen's title (Accueil / Mes IMEIs / Utiliser mon crédit /
/// Profil).
class _ExitIconButton extends StatelessWidget {
  final Color color;
  final VoidCallback onTap;
  const _ExitIconButton({required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Quitter le service',
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          splashColor: AppColors.cyan.withOpacity(0.12),
          highlightColor: AppColors.cyan.withOpacity(0.08),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: Icon(Icons.logout_rounded, color: color, size: 22),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Section Header ───────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title, trailing;
  final VoidCallback? onTrailingTap;
  const _SectionHeader({required this.title, required this.trailing, this.onTrailingTap});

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
        GestureDetector(
          onTap: onTrailingTap,
          behavior: HitTestBehavior.opaque,
          child: Text(trailing,
              style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.cyan,
                  fontWeight: FontWeight.w500)),
        ),
      ],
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
  final bool loading;
  final String? error;
  final Future<void> Function() onRefresh;
  final VoidCallback onExit;

  const _ImeisTab({
    required this.imeis,
    required this.onAdd,
    required this.loading,
    required this.error,
    required this.onRefresh,
    required this.onExit,
  });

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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(s.myImeis,
                      style: GoogleFonts.dmSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: t.fg,
                          letterSpacing: -0.4)),
                  _ExitIconButton(color: t.fg, onTap: widget.onExit),
                ],
              ),
            ),
            const SizedBox(height: 14),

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

            _FilterChips(
              filter: _filter,
              onSelect: (f) => setState(() => _filter = f),
              statusColor: _statusColor,
              s: s,
            ),
            const SizedBox(height: 10),

            Expanded(
              child: widget.loading && widget.imeis.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : (widget.error != null && widget.imeis.isEmpty)
                      ? _ErrorState(
                          message: widget.error!,
                          onRetry: widget.onRefresh,
                          t: t,
                        )
                      : RefreshIndicator(
                          onRefresh: widget.onRefresh,
                          color: AppColors.cyan,
                          child: _ImeiList(
                            filtered: _filtered,
                            imeis: widget.imeis,
                            onUpdate: setState,
                            t: t,
                            s: s,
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
      builder: (_) => AddImeiSheet(onAdd: widget.onAdd),
    );
  }
}

// ─── Error State (used when the initial fetch fails) ──────────────────────────
class _ErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;
  final AppTheme t;
  const _ErrorState({required this.message, required this.onRetry, required this.t});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 30),
          child: Column(
            children: [
              Icon(Icons.wifi_off_rounded, size: 40, color: t.sub),
              const SizedBox(height: 14),
              Text(message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: t.sub, fontSize: 13)),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onRetry,
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      ],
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
      // Still scrollable so RefreshIndicator's pull-to-refresh works.
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 80),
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
          ),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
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