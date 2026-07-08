import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../../../services/auth_service.dart';

/// Displays the PDV's full transaction history — bonuses credited (+) and
/// recharges redeemed (−), merged into a single chronological feed.
/// Sourced from GET /pdv/bonus-history + GET /pdv/redemption-history.
class BonusHistoryScreen extends StatefulWidget {
  const BonusHistoryScreen({super.key});

  @override
  State<BonusHistoryScreen> createState() => _BonusHistoryScreenState();
}

enum _TxType { bonus, redemption }

class _Transaction {
  final _TxType type;
  final String date;
  final String title;
  final String subtitle;
  final double amount; // always positive; sign applied by [type]

  const _Transaction({
    required this.type,
    required this.date,
    required this.title,
    required this.subtitle,
    required this.amount,
  });
}

class _BonusHistoryScreenState extends State<BonusHistoryScreen> {
  final _authService = AuthService();

  bool _loading = true;
  String? _error;
  List<_Transaction> _transactions = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _authService.getBonusHistory(),
        _authService.getRedemptionHistory(),
      ]);
      final bonusHistory = results[0] as PDVBonusHistory;
      final redemptionHistory = results[1] as PDVRedemptionHistory;

      final txs = <_Transaction>[
        ...bonusHistory.lines.map((l) => _Transaction(
              type: _TxType.bonus,
              date: l.date,
              title: l.productName.isNotEmpty ? l.productName : 'ZTE Device',
              subtitle:
                  (l.imei != null && l.imei!.isNotEmpty) ? 'IMEI ${l.imei}' : '',
              amount: l.bonusAmount,
            )),
        ...redemptionHistory.lines.map((l) => _Transaction(
              type: _TxType.redemption,
              date: l.date,
              title: l.operator.isNotEmpty ? l.operator : 'Recharge',
              subtitle: l.phone,
              amount: l.amount,
            )),
      ];

      // Most recent first. Backend dates are 'YYYY-MM-DD HH:MM:SS',
      // which sort correctly lexicographically as plain strings.
      txs.sort((a, b) => b.date.compareTo(a.date));

      if (!mounted) return;
      setState(() {
        _transactions = txs;
        _loading = false;
      });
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
    final t = AppTheme.of(context);

    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.bg,
        elevation: 0,
        iconTheme: IconThemeData(color: t.fg),
        title: Text(
          'Historique',
          style: TextStyle(color: t.fg, fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          color: AppColors.cyan,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : (_error != null)
                  ? _ErrorBody(message: _error!, onRetry: _load, t: t)
                  : (_transactions.isEmpty)
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 80),
                              child: Center(
                                child: Text(
                                  'Aucune transaction pour le moment.',
                                  style: TextStyle(color: t.sub, fontSize: 13),
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                          itemCount: _transactions.length,
                          itemBuilder: (context, i) =>
                              _TransactionTile(tx: _transactions[i], t: t),
                        ),
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final _Transaction tx;
  final AppTheme t;
  const _TransactionTile({required this.tx, required this.t});

  @override
  Widget build(BuildContext context) {
    final isBonus = tx.type == _TxType.bonus;
    final color = isBonus ? AppColors.green : AppColors.red;
    final bgColor = isBonus ? AppColors.greenBg : AppColors.redBg;
    final icon =
        isBonus ? Icons.card_giftcard_rounded : Icons.sim_card_download_rounded;
    final sign = isBonus ? '+' : '−';

    final amountText = tx.amount == tx.amount.roundToDouble()
        ? tx.amount.toInt().toString()
        : tx.amount.toStringAsFixed(2);

    final subtitleParts = <String>[
      if (tx.subtitle.isNotEmpty) tx.subtitle,
      if (tx.date.isNotEmpty) tx.date,
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: AppRadius.bmd,
        border: Border.all(color: t.borderColor, width: 0.8),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: AppRadius.bsm,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  style: TextStyle(
                      color: t.fg, fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitleParts.join(' · '),
                  style: TextStyle(color: t.sub, fontSize: 11.5),
                ),
              ],
            ),
          ),
          Text(
            '$sign$amountText DZD',
            style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;
  final AppTheme t;
  const _ErrorBody({required this.message, required this.onRetry, required this.t});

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
              OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
            ],
          ),
        ),
      ],
    );
  }
}