import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/app_theme.dart';
import '../../../l10n/app_strings.dart';
import '../models/imei_entry.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/app_widgets.dart';
import 'scan_screen.dart';

// ─── File picker helper (top-level to avoid class scope resolution issues) ────
Future<FilePickerResult?> _pickFiles({
  FileType type = FileType.image,
  List<String>? allowedExtensions,
}) =>
    FilePicker.pickFiles(
      allowMultiple: false,
      type: type,
      allowedExtensions: allowedExtensions,
    );


// ─── Add IMEI Sheet ───────────────────────────────────────────────────────────
/// Two-step bottom sheet:
///   Step 0 – enter / scan IMEI
///   Step 1 – upload garantie (required) → preview → retake/change → submit
class AddImeiSheet extends StatefulWidget {
  final void Function(ImeiEntry) onAdd;
  const AddImeiSheet({super.key, required this.onAdd});

  @override
  State<AddImeiSheet> createState() => _AddImeiSheetState();
}

class _AddImeiSheetState extends State<AddImeiSheet> {
  final _imeiCtrl = TextEditingController();
  final _authService = AuthService();

  String? _error;
  int _step = 0;
  AttachedFile? _garantie;

  bool _loading = false;
  String? _submitError;

  bool get _isMobile =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  @override
  void dispose() {
    _imeiCtrl.dispose();
    super.dispose();
  }

  // ── Validation & navigation ────────────────────────────────────────────────
  bool _validate(String v) => RegExp(r'^\d{15}$').hasMatch(v);

  void _goToGarantie() {
    final v = _imeiCtrl.text.trim();
    if (!_validate(v)) {
      setState(() => _error = S.of(context).imeiInvalid);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() { _step = 1; _error = null; });
  }

  // ── File pickers ───────────────────────────────────────────────────────────
  Future<void> _pickCamera()  async => _applyGarantie(await _pickFiles());
  Future<void> _pickGallery() async => _applyGarantie(await _pickFiles());
  Future<void> _pickFile()    async => _applyGarantie(await _pickFiles(
    type: FileType.custom,
    allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
  ));

  void _applyGarantie(FilePickerResult? result) {
    if (result == null || result.files.isEmpty) return;
    final f = result.files.first;
    if (f.path == null) return;
    setState(() { _garantie = AttachedFile.fromPlatform(f); _submitError = null; });
  }

  // ── Submit (real backend call) ───────────────────────────────────────────────
  Future<void> _submit() async {
    final garantie = _garantie;
    final v = _imeiCtrl.text.trim();
    if (garantie == null || _loading) return;

    setState(() { _loading = true; _submitError = null; });

    try {
      final bytes = await File(garantie.path).readAsBytes();
      final photoB64 = base64Encode(bytes);

      final result = await _authService.scanImei(
        imei: v,
        warrantyPhotoBase64: photoB64,
        warrantyFilename: garantie.name,
      );

      if (!mounted) return;

      // Build the entry from the real Odoo response, but keep the locally
      // picked file attached so the detail screen can preview it right away
      // (the backend doesn't echo the photo back in the scan response).
      final entry = ImeiEntry.fromJson(result).copyWith(garantie: garantie);

      widget.onAdd(entry);
      Navigator.pop(context);

      final s = S.of(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${s.imeiSuccess} ($v)'),
        backgroundColor: AppColors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.bsm),
      ));
    } catch (e) {
      if (!mounted) return;
      // Odoo JSON-RPC faults can come back as a huge dict/traceback string —
      // keep it short and readable so the sheet never overflows.
      var msg = e.toString().replaceFirst('Exception: ', '');
      if (msg.length > 200) {
        msg = '${msg.substring(0, 200)}…';
      }
      setState(() {
        _loading = false;
        _submitError = msg;
      });
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final t = AppTheme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              transitionBuilder: (child, anim) =>
                  FadeTransition(opacity: anim, child: child),
              child: _step == 0
                  ? _StepImei(
                      key: const ValueKey(0),
                      ctrl: _imeiCtrl,
                      error: _error,
                      onErrorClear: () => setState(() => _error = null),
                      onScanTap: () async {
                        FocusScope.of(context).unfocus();
                        final imei = await ScanScreen.push(context);
                        if (imei != null && mounted) {
                          setState(() { _imeiCtrl.text = imei; _error = null; });
                        }
                      },
                      onNext: _goToGarantie,
                      s: s, t: t,
                    )
                  : _StepGarantie(
                      key: const ValueKey(1),
                      garantie: _garantie,
                      isMobile: _isMobile,
                      loading: _loading,
                      error: _submitError,
                      onCamera:  _loading ? () {} : _pickCamera,
                      onGallery: _loading ? () {} : _pickGallery,
                      onFile:    _loading ? () {} : _pickFile,
                      onBack: _loading ? () {} : () => setState(() { _step = 0; _garantie = null; }),
                      onSubmit: (_garantie != null && !_loading) ? _submit : null,
                      t: t,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Step 0: IMEI input ───────────────────────────────────────────────────────
class _StepImei extends StatelessWidget {
  final TextEditingController ctrl;
  final String? error;
  final VoidCallback onErrorClear;
  final VoidCallback onScanTap;
  final VoidCallback onNext;
  final S s;
  final AppTheme t;

  const _StepImei({
    super.key,
    required this.ctrl,    required this.error,
    required this.onErrorClear, required this.onScanTap,
    required this.onNext,  required this.s, required this.t,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetHandle(),
        const SizedBox(height: 20),
        const _StepIndicator(current: 0),
        const SizedBox(height: 16),
        Text(s.addImeiTitle,
            style: GoogleFonts.dmSans(
                fontSize: 20, fontWeight: FontWeight.w800, color: t.fg)),
        const SizedBox(height: 4),
        Text(s.addImeiSubtitle, style: TextStyle(fontSize: 13, color: t.sub)),
        const SizedBox(height: 24),
        AppInputField(
          controller: ctrl,
          hint: '000000000000000',
          prefixIcon: Icons.phone_android_outlined,
          keyboardType: TextInputType.number,
          maxLength: 15,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => onErrorClear(),
          hasError: error != null,
        ),
        if (error != null) ErrorRow(text: error!),
        const SizedBox(height: 16),
        OutlineButton(
          label: s.scanBarcode,
          icon: Icons.qr_code_scanner_rounded,
          onTap: onScanTap,
        ),
        const SizedBox(height: 10),
        PrimaryButton(label: 'Suivant →', onTap: onNext),
      ],
    );
  }
}

// ─── Step 1: Garantie upload ──────────────────────────────────────────────────
class _StepGarantie extends StatelessWidget {
  final AttachedFile? garantie;
  final bool isMobile;
  final bool loading;
  final String? error;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onFile;
  final VoidCallback onBack;
  final VoidCallback? onSubmit;
  final AppTheme t;

  const _StepGarantie({
    super.key,
    required this.garantie,  required this.isMobile,
    required this.loading,   required this.error,
    required this.onCamera,  required this.onGallery, required this.onFile,
    required this.onBack,    required this.onSubmit,  required this.t,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetHandle(),
        const SizedBox(height: 20),
        const _StepIndicator(current: 1),
        const SizedBox(height: 16),
        Row(
          children: [
            GestureDetector(
              onTap: onBack,
              child: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 18, color: t.sub),
            ),
            const SizedBox(width: 8),
            Text('Garantie',
                style: GoogleFonts.dmSans(
                    fontSize: 20, fontWeight: FontWeight.w800, color: t.fg)),
          ],
        ),
        const SizedBox(height: 4),
        Text('Joignez la carte de garantie du téléphone',
            style: TextStyle(fontSize: 13, color: t.sub)),
        const SizedBox(height: 20),

        if (garantie == null) ...[
          if (isMobile) ...[
            _GarantieOption(
              icon: Icons.camera_alt_rounded, color: AppColors.cyan,
              label: 'Prendre une photo', sub: 'Photo de la garantie',
              onTap: onCamera,
            ),
            const SizedBox(height: 10),
          ],
          _GarantieOption(
            icon: Icons.photo_library_rounded, color: const Color(0xFF8B5CF6),
            label: 'Depuis la galerie', sub: 'Choisir une image existante',
            onTap: onGallery,
          ),
          const SizedBox(height: 10),
          _GarantieOption(
            icon: Icons.attach_file_rounded, color: AppColors.amber,
            label: 'Fichier (PDF / Word)', sub: 'Importer un document',
            onTap: onFile,
          ),
          const SizedBox(height: 16),
          _LockedSubmitHint(),
        ] else ...[
          _GarantiePreview(file: garantie!, t: t),
          const SizedBox(height: 12),
          Row(
            children: [
              if (isMobile) ...[
                Expanded(child: _ActionButton(
                  icon: Icons.camera_alt_rounded,
                  label: 'Reprendre', onTap: onCamera)),
                const SizedBox(width: 8),
              ],
              Expanded(child: _ActionButton(
                icon: Icons.swap_horiz_rounded,
                label: 'Changer', onTap: onFile)),
            ],
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            ErrorRow(text: error!),
          ],
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Soumettre',
            onTap: onSubmit,
            loading: loading,
          ),
        ],
      ],
    );
  }
}

// ─── Garantie Preview ─────────────────────────────────────────────────────────
class _GarantiePreview extends StatelessWidget {
  final AttachedFile file;
  final AppTheme t;
  const _GarantiePreview({required this.file, required this.t});

  @override
  Widget build(BuildContext context) {
    if (file.isImage) {
      return ClipRRect(
        borderRadius: AppRadius.bmd,
        child: Stack(
          children: [
            SizedBox(
              height: 180, width: double.infinity,
              child: Image.file(File(file.path), fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    height: 180, color: Colors.grey.withOpacity(0.1),
                    child: const Center(child: Icon(Icons.broken_image_rounded,
                        color: Colors.grey, size: 40)),
                  )),
            ),
            Positioned(
              top: 10, right: 10,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
              ),
            ),
          ],
        ),
      );
    }

    final (icon, color) = switch (file.extension.toLowerCase()) {
      'pdf'           => (Icons.picture_as_pdf_rounded, Colors.redAccent),
      'doc' || 'docx' => (Icons.description_rounded, const Color(0xFF2B579A)),
      _               => (Icons.insert_drive_file_rounded, Colors.grey),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.inputFill,
        borderRadius: AppRadius.bmd,
        border: Border.all(color: AppColors.green.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Text(file.name,
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                    color: t.fg)),
          ),
          const Icon(Icons.check_circle_rounded,
              color: AppColors.green, size: 22),
        ],
      ),
    );
  }
}

// ─── Garantie Option Row ──────────────────────────────────────────────────────
class _GarantieOption extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label, sub;
  final VoidCallback onTap;

  const _GarantieOption({
    required this.icon, required this.color,
    required this.label, required this.sub, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : Colors.black.withOpacity(0.03),
          borderRadius: AppRadius.bsm,
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12), borderRadius: AppRadius.bsm),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14,
                          color: isDark ? Colors.white : AppColors.lightFg)),
                  Text(sub,
                      style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 13, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}

// ─── Small Action Button (Reprendre / Changer) ────────────────────────────────
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.07)
              : Colors.black.withOpacity(0.04),
          borderRadius: AppRadius.bsm,
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.black.withOpacity(0.08),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: AppColors.cyan),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                    color: AppColors.cyan)),
          ],
        ),
      ),
    );
  }
}

// ─── Locked Submit Hint ───────────────────────────────────────────────────────
class _LockedSubmitHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.12),
        borderRadius: AppRadius.bsm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline_rounded, size: 15, color: Colors.grey[400]),
          const SizedBox(width: 8),
          Text('Joignez la garantie pour soumettre',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                  color: Colors.grey[400])),
        ],
      ),
    );
  }
}

// ─── Step Indicator ───────────────────────────────────────────────────────────
class _StepIndicator extends StatelessWidget {
  final int current;
  const _StepIndicator({required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(2, (i) {
        final active = i == current;
        final done   = i < current;
        return Row(
          children: [
            if (i > 0)
              Container(
                width: 28, height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                color: done ? AppColors.cyan : Colors.grey.withOpacity(0.25),
              ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: active ? 24 : 20,
              height: active ? 24 : 20,
              decoration: BoxDecoration(
                color: active
                    ? AppColors.cyan
                    : done
                        ? AppColors.cyan.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: done
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 12)
                    : Text('${i + 1}',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                            color: active ? Colors.white : Colors.grey)),
              ),
            ),
          ],
        );
      }),
    );
  }
}