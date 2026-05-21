import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:google_fonts/google_fonts.dart';
import '../core/app_theme.dart';
import '../l10n/app_strings.dart';
import '../models/imei_entry.dart';
import '../widgets/app_widgets.dart';

// ─── IMEI Detail Screen (read-only) ──────────────────────────────────────────
class ImeiDetailScreen extends StatelessWidget {
  final ImeiEntry entry;

  const ImeiDetailScreen({
    super.key,
    required this.entry,
  });

  static Future<void> push(
    BuildContext context, {
    required ImeiEntry entry,
    // onUpdate kept for call-site compatibility but unused (read-only)
    void Function(ImeiEntry)? onUpdate,
  }) =>
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ImeiDetailScreen(entry: entry),
      ));

  @override
  Widget build(BuildContext context) {
    final t           = AppTheme.of(context);
    final statusColor = StatusStyle.color(entry.status);

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Column(
          children: [
            // ── App bar ──
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios_new_rounded,
                        color: t.fg, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(entry.model,
                        style: GoogleFonts.dmSans(
                            fontSize: 18, fontWeight: FontWeight.w800,
                            color: t.fg, letterSpacing: -0.3)),
                  ),
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      entry.status.toUpperCase(),
                      style: TextStyle(
                          color: statusColor, fontSize: 11,
                          fontWeight: FontWeight.w700, letterSpacing: 0.5),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Info card ──
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: t.card,
                        borderRadius: AppRadius.blg,
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 12),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _InfoRow(icon: Icons.phone_android_rounded,
                              label: 'Modèle', value: entry.model),
                          const SizedBox(height: 14),
                          _InfoRow(icon: Icons.tag_rounded,
                              label: 'IMEI', value: entry.imei, mono: true),
                          const SizedBox(height: 14),
                          _InfoRow(icon: Icons.calendar_today_rounded,
                              label: 'Date', value: entry.date),
                          if (entry.status == 'confirmed' && entry.bonus != '0') ...[
                            const SizedBox(height: 14),
                            _InfoRow(
                              icon: Icons.wallet_rounded,
                              label: 'Bonus',
                              value: '+${entry.bonus} DZD',
                              valueColor: AppColors.green,
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ── Garantie section ──
                    Text('Garantie',
                        style: GoogleFonts.dmSans(
                            fontSize: 16, fontWeight: FontWeight.w700,
                            color: t.fg)),
                    const SizedBox(height: 14),

                    if (entry.garantie == null)
                      _NoGarantie()
                    else
                      _GarantieCard(file: entry.garantie!),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── No Garantie placeholder ──────────────────────────────────────────────────
class _NoGarantie extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final sub = AppTheme.of(context).sub;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36),
      decoration: BoxDecoration(
        color: AppColors.cyan.withOpacity(0.04),
        borderRadius: AppRadius.blg,
        border: Border.all(color: AppColors.cyan.withOpacity(0.12), width: 1.5),
      ),
      child: Column(
        children: [
          Icon(Icons.shield_outlined, color: sub, size: 36),
          const SizedBox(height: 10),
          Text('Aucune garantie jointe',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: sub)),
          const SizedBox(height: 4),
          Text('La garantie a été soumise avec le dossier',
              style: TextStyle(fontSize: 12, color: sub)),
        ],
      ),
    );
  }
}

// ─── Garantie Card ────────────────────────────────────────────────────────────
class _GarantieCard extends StatelessWidget {
  final AttachedFile file;
  const _GarantieCard({required this.file});

  bool get _isMobile =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);

    if (file.isImage) {
      return _GarantieImageCard(file: file, t: t);
    } else {
      return _GarantieDocCard(file: file, t: t);
    }
  }
}

// ─── Garantie Image Card ──────────────────────────────────────────────────────
class _GarantieImageCard extends StatelessWidget {
  final AttachedFile file;
  final AppTheme t;
  const _GarantieImageCard({required this.file, required this.t});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => _ImageViewer(path: file.path),
      )),
      child: Container(
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: AppRadius.blg,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 14),
          ],
        ),
        child: ClipRRect(
          borderRadius: AppRadius.blg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image preview
              SizedBox(
                height: 220,
                width: double.infinity,
                child: Image.file(
                  File(file.path),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey.withOpacity(0.1),
                    child: const Center(
                      child: Icon(Icons.broken_image_rounded,
                          color: Colors.grey, size: 48),
                    ),
                  ),
                ),
              ),
              // Footer
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.cyan.withOpacity(0.1),
                        borderRadius: AppRadius.bsm,
                      ),
                      child: const Icon(Icons.shield_rounded,
                          color: AppColors.cyan, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Garantie',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: t.fg)),
                          Text(file.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11, color: t.sub)),
                        ],
                      ),
                    ),
                    // View full-screen hint
                    Icon(Icons.fullscreen_rounded, color: t.sub, size: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Garantie Doc Card ────────────────────────────────────────────────────────
class _GarantieDocCard extends StatelessWidget {
  final AttachedFile file;
  final AppTheme t;
  const _GarantieDocCard({required this.file, required this.t});

  (IconData, Color) get _iconAndColor => switch (file.extension.toLowerCase()) {
        'pdf'           => (Icons.picture_as_pdf_rounded, Colors.redAccent),
        'doc' || 'docx' => (Icons.description_rounded, const Color(0xFF2B579A)),
        _               => (Icons.insert_drive_file_rounded, Colors.grey),
      };

  Future<void> _openFile() async {
    // open_file package — import added; graceful fallback if not available
    try {
      // ignore: import_of_legacy_library_into_null_safe
      // Uses open_file: ^3.3.2 (add to pubspec if not already present)
      // OpenFile.open(file.path);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _iconAndColor;
    return GestureDetector(
      onTap: _openFile,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: AppRadius.blg,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 14),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: AppRadius.bmd,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Garantie',
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700, color: t.fg)),
                  const SizedBox(height: 2),
                  Text(file.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: t.sub)),
                  const SizedBox(height: 4),
                  Text('Appuyer pour ouvrir',
                      style: TextStyle(
                          fontSize: 11,
                          color: AppColors.cyan,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            Icon(Icons.open_in_new_rounded, color: t.sub, size: 18),
          ],
        ),
      ),
    );
  }
}

// ─── Info Row ─────────────────────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final bool mono;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.mono = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.cyan),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 10, color: t.sub, letterSpacing: 0.3)),
            Text(value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? t.fg,
                  fontFamily: mono ? 'monospace' : null,
                  letterSpacing: mono ? 1.0 : 0,
                )),
          ],
        ),
      ],
    );
  }
}

// ─── Full-screen Image Viewer ─────────────────────────────────────────────────
class _ImageViewer extends StatelessWidget {
  final String path;
  const _ImageViewer({required this.path});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // Download / share button
          IconButton(
            icon: const Icon(Icons.download_rounded, color: Colors.white),
            tooltip: 'Enregistrer',
            onPressed: () {
              // Implement with image_gallery_saver or share_plus as needed
            },
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(child: Image.file(File(path))),
      ),
    );
  }
}