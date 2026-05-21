import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_theme.dart';
import '../l10n/app_strings.dart';
import '../models/imei_entry.dart';
import '../widgets/app_widgets.dart';

// ─── IMEI Detail Screen ───────────────────────────────────────────────────────
class ImeiDetailScreen extends StatefulWidget {
  final ImeiEntry entry;
  final void Function(ImeiEntry updated) onUpdate;

  const ImeiDetailScreen({
    super.key,
    required this.entry,
    required this.onUpdate,
  });

  static Future<void> push(
    BuildContext context, {
    required ImeiEntry entry,
    required void Function(ImeiEntry) onUpdate,
  }) =>
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ImeiDetailScreen(entry: entry, onUpdate: onUpdate),
      ));

  @override
  State<ImeiDetailScreen> createState() => _ImeiDetailScreenState();
}

class _ImeiDetailScreenState extends State<ImeiDetailScreen> {
  late ImeiEntry _entry;

  @override
  void initState() {
    super.initState();
    _entry = widget.entry;
  }

  void _pushUpdate() => widget.onUpdate(_entry);

  bool get _isMobile =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  // ── File pickers ────────────────────────────────────────────────────────────
  Future<void> _pickGallery() async {
    final result = await FilePicker.pickFiles(type: FileType.image);
    _applyFiles(result);
  }

  Future<void> _takePhoto() async {
    final result = await FilePicker.pickFiles(allowMultiple: false, type: FileType.image);
    _applyFiles(result);
  }

  Future<void> _pickDocument() async {
    final result = await FilePicker.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
    );
    _applyFiles(result);
  }

  void _applyFiles(FilePickerResult? result) {
    if (result == null || result.files.isEmpty) return;
    setState(() {
      _entry = _entry.copyWithFiles([
        ..._entry.attachments,
        ...result.files
            .where((f) => f.path != null)
            .map(AttachedFile.fromPlatform),
      ]);
    });
    _pushUpdate();
  }

  void _deleteAttachment(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.blg),
        title: const Text('Supprimer ?'),
        content: const Text('Ce fichier sera retiré de la liste.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              final updated = List<AttachedFile>.from(_entry.attachments)
                ..removeAt(index);
              setState(() => _entry = _entry.copyWithFiles(updated));
              _pushUpdate();
            },
            child: const Text('Supprimer',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _showAddSheet() {
    final t = AppTheme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            const SizedBox(height: 20),
            Text('Ajouter un fichier',
                style: GoogleFonts.dmSans(
                    fontSize: 18, fontWeight: FontWeight.w800, color: t.fg)),
            const SizedBox(height: 6),
            Text('Carte de garantie, facture, photo...',
                style: TextStyle(fontSize: 13, color: t.sub)),
            const SizedBox(height: 24),
            if (_isMobile) ...[
              _SourceOption(
                icon: Icons.camera_alt_rounded,
                color: AppColors.cyan,
                label: 'Prendre une photo',
                sub: "Ouvrir l'appareil photo",
                onTap: () { Navigator.pop(context); _takePhoto(); },
              ),
              const SizedBox(height: 12),
            ],
            _SourceOption(
              icon: Icons.photo_library_rounded,
              color: const Color(0xFF8B5CF6),
              label: 'Images',
              sub: _isMobile
                  ? 'Sélectionner depuis la galerie'
                  : 'Sélectionner des images',
              onTap: () { Navigator.pop(context); _pickGallery(); },
            ),
            const SizedBox(height: 12),
            _SourceOption(
              icon: Icons.attach_file_rounded,
              color: AppColors.amber,
              label: 'Document',
              sub: 'PDF, Word, image...',
              onTap: () { Navigator.pop(context); _pickDocument(); },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t           = AppTheme.of(context);
    final statusColor = StatusStyle.color(_entry.status);

    return Scaffold(
      backgroundColor: t.bg,
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddSheet,
        backgroundColor: AppColors.cyan,
        elevation: 4,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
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
                    child: Text(_entry.model,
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
                      _entry.status.toUpperCase(),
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
                              label: 'Modèle', value: _entry.model),
                          const SizedBox(height: 14),
                          _InfoRow(icon: Icons.tag_rounded,
                              label: 'IMEI', value: _entry.imei, mono: true),
                          const SizedBox(height: 14),
                          _InfoRow(icon: Icons.calendar_today_rounded,
                              label: 'Date', value: _entry.date),
                          if (_entry.status == 'confirmed' && _entry.bonus != '0') ...[
                            const SizedBox(height: 14),
                            _InfoRow(
                              icon: Icons.wallet_rounded,
                              label: 'Bonus',
                              value: '+${_entry.bonus} DZD',
                              valueColor: AppColors.green,
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ── Attachments header ──
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Pièces jointes',
                            style: GoogleFonts.dmSans(
                                fontSize: 16, fontWeight: FontWeight.w700,
                                color: t.fg)),
                        Text(
                          '${_entry.attachments.length} '
                          'fichier${_entry.attachments.length != 1 ? 's' : ''}',
                          style: TextStyle(fontSize: 12, color: t.sub),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    if (_entry.attachments.isEmpty)
                      _EmptyAttachments(onTap: _showAddSheet)
                    else
                      _AttachmentsGrid(
                        attachments: _entry.attachments,
                        onDelete: _deleteAttachment,
                      ),

                    const SizedBox(height: 100),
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

// ─── Empty Attachments ────────────────────────────────────────────────────────
class _EmptyAttachments extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptyAttachments({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final sub = AppTheme.of(context).sub;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40),
        decoration: BoxDecoration(
          color: AppColors.cyan.withOpacity(0.05),
          borderRadius: AppRadius.blg,
          border: Border.all(
              color: AppColors.cyan.withOpacity(0.15),
              width: 1.5,
              strokeAlign: BorderSide.strokeAlignInside),
        ),
        child: Column(
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: AppColors.cyan.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add_rounded,
                  color: AppColors.cyan, size: 28),
            ),
            const SizedBox(height: 12),
            Text('Aucun fichier joint',
                style: TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 14, color: sub)),
            const SizedBox(height: 4),
            Text('Appuyez pour ajouter la garantie\nou un document',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: sub)),
          ],
        ),
      ),
    );
  }
}

// ─── Attachments Grid ─────────────────────────────────────────────────────────
class _AttachmentsGrid extends StatelessWidget {
  final List<AttachedFile> attachments;
  final void Function(int) onDelete;

  const _AttachmentsGrid({required this.attachments, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.85,
      ),
      itemCount: attachments.length,
      itemBuilder: (_, i) => _AttachmentTile(
        file: attachments[i],
        onDelete: () => onDelete(i),
        onTap: () {
          if (attachments[i].isImage) {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => _ImageViewer(path: attachments[i].path),
            ));
          }
        },
      ),
    );
  }
}

// ─── Single Attachment Tile ───────────────────────────────────────────────────
class _AttachmentTile extends StatelessWidget {
  final AttachedFile file;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const _AttachmentTile({
    required this.file, required this.onDelete, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = AppTheme.of(context).card;
    final sub  = AppTheme.of(context).sub;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: card,
              borderRadius: AppRadius.bsm,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
              ],
            ),
            child: ClipRRect(
              borderRadius: AppRadius.bsm,
              child: file.isImage
                  ? Image.file(File(file.path),
                      fit: BoxFit.cover,
                      width: double.infinity, height: double.infinity,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.broken_image_rounded,
                            color: Colors.grey, size: 32),
                      ))
                  : _DocPreview(file: file, sub: sub),
            ),
          ),
          Positioned(
            top: 6, right: 6,
            child: GestureDetector(
              onTap: onDelete,
              child: Container(
                width: 24, height: 24,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close_rounded,
                    color: Colors.white, size: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Doc Preview ──────────────────────────────────────────────────────────────
class _DocPreview extends StatelessWidget {
  final AttachedFile file;
  final Color sub;
  const _DocPreview({required this.file, required this.sub});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (file.extension.toLowerCase()) {
      'pdf'            => (Icons.picture_as_pdf_rounded, Colors.redAccent),
      'doc' || 'docx'  => (Icons.description_rounded, const Color(0xFF2B579A)),
      _                => (Icons.insert_drive_file_rounded, Colors.grey),
    };
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 36),
          const SizedBox(height: 6),
          Text(file.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: sub)),
        ],
      ),
    );
  }
}

// ─── Source Option (in add-file sheet) ───────────────────────────────────────
class _SourceOption extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label, sub;
  final VoidCallback onTap;

  const _SourceOption({
    required this.icon, required this.color,
    required this.label, required this.sub,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : Colors.black.withOpacity(0.03),
          borderRadius: AppRadius.bsm,
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: AppRadius.bsm,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14,
                          color: isDark ? Colors.white : AppColors.lightFg)),
                  Text(sub,
                      style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey[400]),
          ],
        ),
      ),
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
      ),
      body: Center(
        child: InteractiveViewer(child: Image.file(File(path))),
      ),
    );
  }
}