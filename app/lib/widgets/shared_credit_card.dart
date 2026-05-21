import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class SharedCreditCard extends StatelessWidget {
  final double amount;
  final bool isDark;
  final String titleLabel;
  final String currencyLabel;
  final List<Color> gradientColors;
  final Widget? topTrailing;
  final Widget? bottomLeading;
  final Widget? bottomTrailing;

  const SharedCreditCard({
    super.key,
    required this.amount,
    required this.isDark,
    required this.titleLabel,
    this.currencyLabel = 'DZD',
    this.gradientColors = const [Color(0xFF0099D6), Color(0xFF005B8E)],
    this.topTrailing,
    this.bottomLeading,
    this.bottomTrailing,
  });

  @override
  Widget build(BuildContext context) {
    // Elegant number spacing formatting for standard financial tracking (e.g. 12 500)
    final formattedAmount = amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]} ',
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppRadius.bxl,
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withOpacity(isDark ? 0.28 : 0.22),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Graphic abstract vector background elements
          Positioned(
            right: -24,
            top: -34,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            right: 26,
            top: 26,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),

          // Structural Data
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    titleLabel,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      letterSpacing: 0.3,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (topTrailing != null) topTrailing!,
                ],
              ),
              const SizedBox(height: 10),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: formattedAmount,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.5,
                        height: 1,
                      ),
                    ),
                    TextSpan(
                      text: '  $currencyLabel',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (bottomLeading != null || bottomTrailing != null) ...[
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (bottomLeading != null) Expanded(child: bottomLeading!),
                    if (bottomTrailing != null) bottomTrailing!,
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}