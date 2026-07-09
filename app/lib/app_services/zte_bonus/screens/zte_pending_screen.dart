import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/app_theme.dart';
import '../../../l10n/app_strings.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/app_widgets.dart';
import 'home_screen.dart';

/// Shown while the user's ZTE PDV request is waiting on admin approval
/// in Odoo (zte.pdv record exists, but the group_zte_pdv security group
/// hasn't been assigned yet). Lets them manually re-check the status
/// instead of forcing a logout/login.
class ZtePendingScreen extends StatefulWidget {
  const ZtePendingScreen({super.key});

  @override
  State<ZtePendingScreen> createState() => _ZtePendingScreenState();
}

class _ZtePendingScreenState extends State<ZtePendingScreen> {
  final _authService = AuthService();
  bool _checking = false;
  String? _message;

  Future<void> _checkStatus() async {
    setState(() { _checking = true; _message = null; });

    try {
      final user = await _authService.refreshProfile();
      final zte = user.serviceStatus('ZTE');

      if (!mounted) return;

      if (zte != null && zte.isApproved) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
        return;
      }

      setState(() {
        _checking = false;
        _message = S.of(context).stillPending;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _message = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s  = S.of(context);
    final t  = AppTheme.of(context);
    final bg = t.isDark ? const Color(0xFF080808) : const Color(0xFFF4F7FB);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: const BackButton(),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 88, height: 88,
                decoration: BoxDecoration(
                  color: AppColors.amberBg,
                  borderRadius: AppRadius.bxl,
                ),
                child: const Icon(Icons.schedule_rounded,
                    color: AppColors.amber, size: 40),
              ),
              const SizedBox(height: 28),

              Text(
                s.pendingTitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(
                  fontSize: 22,
                  color: t.fg,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                s.pendingSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: t.sub, height: 1.5),
              ),

              if (_message != null) ...[
                const SizedBox(height: 20),
                Text(
                  _message!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.amber,
                      fontSize: 13,
                      fontWeight: FontWeight.w600),
                ),
              ],

              const SizedBox(height: 32),

              PrimaryButton(
                label: s.checkStatus,
                loading: _checking,
                onTap: _checkStatus,
              ),
            ],
          ),
        ),
      ),
    );
  }
}