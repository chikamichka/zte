import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../../../l10n/app_strings.dart';

// ─── Credit Card ──────────────────────────────────────────────────────────────
class CreditCard extends StatelessWidget {
  final double credit;
  final bool isDark;
  final String? wilaya;
  final VoidCallback? onUsePressed;
  const CreditCard({
    super.key,
    required this.credit,
    required this.isDark,
    this.wilaya,
    this.onUsePressed,
  });

  String get _formatted => credit
      .toStringAsFixed(0)
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]} ');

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
              Text.rich(TextSpan(children: [
                TextSpan(
                  text: _formatted,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.5,
                    height: 1,
                  ),
                ),
                const TextSpan(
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
                    Text(
                      (wilaya != null && wilaya!.isNotEmpty) ? wilaya! : s.sellerCity,
                      style: const TextStyle(
                          color: Colors.white60, fontSize: 12),
                    ),
                  ]),
                  GestureDetector(
                    onTap: onUsePressed,
                    behavior: HitTestBehavior.opaque,
                    child: _UseCreditButton(label: s.useCredit),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Active Badge ─────────────────────────────────────────────────────────────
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

// ─── Use Credit Button ────────────────────────────────────────────────────────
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