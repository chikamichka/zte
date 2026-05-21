import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:google_fonts/google_fonts.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  /// Push this screen and await the scanned IMEI string (or null if cancelled)
  static Future<String?> push(BuildContext context) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ScanScreen()),
    );
  }

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  final MobileScannerController _ctrl = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
    formats: [BarcodeFormat.code128, BarcodeFormat.code39, BarcodeFormat.ean13],
  );

  bool _detected = false;
  bool _torchOn = false;
  String? _lastRaw;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ctrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _ctrl.start();
    if (state == AppLifecycleState.paused) _ctrl.stop();
  }

  // ── Extracts a 15-digit IMEI from whatever the barcode contains ──────────────
  String? _extractImei(String raw) {
    // Some labels encode "IMEI:867832080714593" or just the number
    final clean = raw.replaceAll(RegExp(r'\D'), '');
    // An IMEI is exactly 15 digits
    final match = RegExp(r'\d{15}').firstMatch(clean);
    return match?.group(0);
  }

  void _onDetect(BarcodeCapture capture) {
    if (_detected) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;

      final imei = _extractImei(raw);
      if (imei != null) {
        _detected = true;
        HapticFeedback.mediumImpact();
        _ctrl.stop();
        // Small delay so the user sees the success state before popping
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) Navigator.of(context).pop(imei);
        });
        setState(() => _lastRaw = imei);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Camera feed ────────────────────────────────────────────────────
          MobileScanner(
            controller: _ctrl,
            onDetect: _onDetect,
          ),

          // ── Darkened overlay with cutout ───────────────────────────────────
          _ScanOverlay(detected: _detected),

          // ── Top bar ────────────────────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Close
                  _IconBtn(
                    icon: Icons.close_rounded,
                    onTap: () => Navigator.of(context).pop(null),
                  ),
                  Text(
                    'Scanner IMEI',
                    style: GoogleFonts.dmSans(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  // Torch
                  _IconBtn(
                    icon: _torchOn
                        ? Icons.flash_on_rounded
                        : Icons.flash_off_rounded,
                    active: _torchOn,
                    onTap: () {
                      _ctrl.toggleTorch();
                      setState(() => _torchOn = !_torchOn);
                    },
                  ),
                ],
              ),
            ),
          ),

          // ── Bottom hint / success state ────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _BottomHint(detected: _detected, imei: _lastRaw),
          ),
        ],
      ),
    );
  }
}

// ─── Scan Overlay ─────────────────────────────────────────────────────────────
class _ScanOverlay extends StatelessWidget {
  final bool detected;
  const _ScanOverlay({required this.detected});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    const cutW = 300.0;
    const cutH = 120.0;
    final cutTop = (size.height - cutH) / 2 - 40;
    final cutLeft = (size.width - cutW) / 2;

    return CustomPaint(
      size: size,
      painter: _OverlayPainter(
        cutRect: Rect.fromLTWH(cutLeft, cutTop, cutW, cutH),
        detected: detected,
      ),
    );
  }
}

class _OverlayPainter extends CustomPainter {
  final Rect cutRect;
  final bool detected;
  const _OverlayPainter({required this.cutRect, required this.detected});

  @override
  void paint(Canvas canvas, Size size) {
    final shadow = Paint()..color = Colors.black.withOpacity(0.65);
    final full = Rect.fromLTWH(0, 0, size.width, size.height);

    // Darken everything outside the cutout
    final path = Path()
      ..addRect(full)
      ..addRRect(
          RRect.fromRectAndRadius(cutRect, const Radius.circular(12)))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, shadow);

    // Corner brackets
    final bracketColor = detected
        ? const Color(0xFF22C55E)
        : const Color(0xFF00AEEF);
    final bracket = Paint()
      ..color = bracketColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 24.0;
    const r = 12.0;
    final l = cutRect.left;
    final t = cutRect.top;
    final rr = cutRect.right;
    final b = cutRect.bottom;

    // Top-left
    canvas.drawLine(Offset(l + r, t), Offset(l + r + len, t), bracket);
    canvas.drawLine(Offset(l, t + r), Offset(l, t + r + len), bracket);
    canvas.drawArc(Rect.fromLTWH(l, t, r * 2, r * 2), 3.14, -1.57, false, bracket);
    // Top-right
    canvas.drawLine(Offset(rr - r - len, t), Offset(rr - r, t), bracket);
    canvas.drawLine(Offset(rr, t + r), Offset(rr, t + r + len), bracket);
    canvas.drawArc(Rect.fromLTWH(rr - r * 2, t, r * 2, r * 2), 0, -1.57, false, bracket);
    // Bottom-left
    canvas.drawLine(Offset(l + r, b), Offset(l + r + len, b), bracket);
    canvas.drawLine(Offset(l, b - r - len), Offset(l, b - r), bracket);
    canvas.drawArc(Rect.fromLTWH(l, b - r * 2, r * 2, r * 2), 3.14, 1.57, false, bracket);
    // Bottom-right
    canvas.drawLine(Offset(rr - r - len, b), Offset(rr - r, b), bracket);
    canvas.drawLine(Offset(rr, b - r - len), Offset(rr, b - r), bracket);
    canvas.drawArc(Rect.fromLTWH(rr - r * 2, b - r * 2, r * 2, r * 2), 0, 1.57, false, bracket);

    // Scan line (only when not yet detected)
    if (!detected) {
      final linePaint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            const Color(0xFF00AEEF).withOpacity(0.8),
            Colors.transparent
          ],
        ).createShader(cutRect)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      final mid = cutRect.top + cutRect.height / 2;
      canvas.drawLine(
          Offset(cutRect.left + 12, mid), Offset(cutRect.right - 12, mid), linePaint);
    }
  }

  @override
  bool shouldRepaint(_OverlayPainter old) =>
      old.detected != detected || old.cutRect != cutRect;
}

// ─── Bottom Hint Panel ────────────────────────────────────────────────────────
class _BottomHint extends StatelessWidget {
  final bool detected;
  final String? imei;
  const _BottomHint({required this.detected, required this.imei});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
      decoration: BoxDecoration(
        color: detected
            ? const Color(0xFF22C55E).withOpacity(0.15)
            : Colors.black.withOpacity(0.6),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: detected
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: Color(0xFF22C55E), size: 36),
                const SizedBox(height: 10),
                Text(
                  'IMEI détecté',
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  imei ?? '',
                  style: const TextStyle(
                    color: Color(0xFF22C55E),
                    fontFamily: 'monospace',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.qr_code_scanner_rounded,
                    color: Colors.white54, size: 28),
                const SizedBox(height: 10),
                Text(
                  'Pointez le code-barres IMEI',
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Visible au dos du téléphone, sous l\'étiquette IMEI',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
    );
  }
}

// ─── Icon Button ──────────────────────────────────────────────────────────────
class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  const _IconBtn(
      {required this.icon, required this.onTap, this.active = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFF00AEEF).withOpacity(0.25)
              : Colors.black.withOpacity(0.4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active
                ? const Color(0xFF00AEEF).withOpacity(0.5)
                : Colors.white.withOpacity(0.15),
          ),
        ),
        child: Icon(icon,
            color: active ? const Color(0xFF00AEEF) : Colors.white,
            size: 20),
      ),
    );
  }
}