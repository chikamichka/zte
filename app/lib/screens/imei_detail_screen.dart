import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import '../l10n/app_strings.dart';
import 'home_screen.dart' show ImeiEntry, AttachedFile;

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
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ImeiDetailScreen(entry: entry, onUpdate: onUpdate),
      ),
    );
  }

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

  void _pushUpdate() {
    widget.onUpdate(_entry);
  }

  // ── Add images ─────────────────────────────────────────────────────────────
  Future<void> _pickGallery() async {
    final result = await FilePicker.pickFiles(
      type: FileType.image,
    );
    if (result == null || result.files.isEmpty) return;
    setState(() {
      _entry = _entry.copyWithFiles([
        ..._entry.attachments,
        ...result.files
            .where((f) => f.path != null)
            .map((f) => AttachedFile.fromPlatform(f)),
      ]);
    });
    _pushUpdate();
  }

  // ── Take photo (mobile only) ────────────────────────────────────────────────
  Future<void> _takePhoto() async {
    final result = await FilePicker.pickFiles(
      allowMultiple: false,
      type: FileType.image,
    );
    if (result == null || result.files.isEmpty) return;
    final f = result.files.first;
    if (f.path == null) return;
    setState(() {
      _entry = _entry.copyWithFiles([
        ..._entry.attachments,
        AttachedFile.fromPlatform(f),
      ]);
    });
    _pushUpdate();
  }

  bool get _isMobile =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  // ── Pick document ───────────────────────────────────────────────────────────
  Future<void> _pickDocument() async {
    final result = await FilePicker.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
    );
    if (result == null || result.files.isEmpty) return;
    setState(() {
      _entry = _entry.copyWithFiles([
        ..._entry.attachments,
        ...result.files
            .where((f) => f.path != null)
            .map((f) => AttachedFile.fromPlatform(f)),
      ]);
    });
    _pushUpdate();
  }

  // ── Delete attachment ────────────────────────────────────────────────────────
  void _deleteAttachment(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
              setState(() {
                _entry = _entry.copyWithFiles(updated);
              });
              _pushUpdate();
            },
            child: const Text('Supprimer',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  // ── Bottom sheet to choose source ───────────────────────────────────────────
  void _showAddSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final fg = isDark ? Colors.white : const Color(0xFF1A1A2E);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Ajouter un fichier',
              style: GoogleFonts.dmSans(
                  fontSize: 18, fontWeight: FontWeight.w800, color: fg),
            ),
            const SizedBox(height: 6),
            Text(
              'Carte de garantie, facture, photo...',
              style: TextStyle(fontSize: 13, color: Colors.grey[500]),
            ),
            const SizedBox(height: 24),
            if (_isMobile) ...[
              _SourceOption(
                icon: Icons.camera_alt_rounded,
                color: const Color(0xFF00AEEF),
                label: 'Prendre une photo',
                sub: 'Ouvrir l\'appareil photo',
                onTap: () {
                  Navigator.pop(context);
                  _takePhoto();
                },
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 12),
            _SourceOption(
              icon: Icons.photo_library_rounded,
              color: const Color(0xFF8B5CF6),
              label: 'Images',
              sub: _isMobile ? 'Sélectionner depuis la galerie' : 'Sélectionner des images',
              onTap: () {
                Navigator.pop(context);
                _pickGallery();
              },
            ),
            const SizedBox(height: 12),
            _SourceOption(
              icon: Icons.attach_file_rounded,
              color: const Color(0xFFF59E0B),
              label: 'Document',
              sub: 'PDF, Word, image...',
              onTap: () {
                Navigator.pop(context);
                _pickDocument();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF111111) : const Color(0xFFF5F7FA);
    final card = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final fg = isDark ? Colors.white : const Color(0xFF1A1A2E);
    final sub = isDark ? Colors.grey[500]! : Colors.grey[500]!;
    final statusColor = _statusColor(_entry.status);

    return Scaffold(
      backgroundColor: bg,
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddSheet,
        backgroundColor: const Color(0xFF00AEEF),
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
                    icon:
                        Icon(Icons.arrow_back_ios_new_rounded, color: fg, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      _entry.model,
                      style: GoogleFonts.dmSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: fg,
                          letterSpacing: -0.3),
                    ),
                  ),
                  // Status badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _entry.status.toUpperCase(),
                      style: TextStyle(
                          color: statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5),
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
                        color: card,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 12)
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _InfoRow(
                            icon: Icons.phone_android_rounded,
                            label: 'Modèle',
                            value: _entry.model,
                            fg: fg,
                            sub: sub,
                          ),
                          const SizedBox(height: 14),
                          _InfoRow(
                            icon: Icons.tag_rounded,
                            label: 'IMEI',
                            value: _entry.imei,
                            fg: fg,
                            sub: sub,
                            mono: true,
                          ),
                          const SizedBox(height: 14),
                          _InfoRow(
                            icon: Icons.calendar_today_rounded,
                            label: 'Date',
                            value: _entry.date,
                            fg: fg,
                            sub: sub,
                          ),
                          if (_entry.status == 'confirmed' &&
                              _entry.bonus != '0') ...[
                            const SizedBox(height: 14),
                            _InfoRow(
                              icon: Icons.wallet_rounded,
                              label: 'Bonus',
                              value: '+${_entry.bonus} DZD',
                              fg: const Color(0xFF22C55E),
                              sub: sub,
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ── Attachments section ──
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Pièces jointes',
                          style: GoogleFonts.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: fg),
                        ),
                        Text(
                          '${_entry.attachments.length} fichier${_entry.attachments.length != 1 ? 's' : ''}',
                          style: TextStyle(fontSize: 12, color: sub),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    if (_entry.attachments.isEmpty)
                      _EmptyAttachments(sub: sub, onTap: _showAddSheet)
                    else
                      _AttachmentsGrid(
                        attachments: _entry.attachments,
                        isDark: isDark,
                        card: card,
                        fg: fg,
                        sub: sub,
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

  Color _statusColor(String s) => switch (s) {
        'confirmed' => const Color(0xFF22C55E),
        'pending' => const Color(0xFFF59E0B),
        'rejected' => Colors.red,
        _ => Colors.grey,
      };
}

// ─── Attachments Grid ─────────────────────────────────────────────────────────
class _AttachmentsGrid extends StatelessWidget {
  final List<AttachedFile> attachments;
  final bool isDark;
  final Color card, fg, sub;
  final void Function(int) onDelete;

  const _AttachmentsGrid({
    required this.attachments,
    required this.isDark,
    required this.card,
    required this.fg,
    required this.sub,
    required this.onDelete,
  });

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
        isDark: isDark,
        card: card,
        sub: sub,
        onDelete: () => onDelete(i),
        onTap: () => _openFile(context, attachments[i]),
      ),
    );
  }

  void _openFile(BuildContext context, AttachedFile file) {
    if (file.isImage) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => _ImageViewer(path: file.path),
      ));
    }
    // For documents, you could open with open_filex package later
  }
}

// ─── Single Attachment Tile ───────────────────────────────────────────────────
class _AttachmentTile extends StatelessWidget {
  final AttachedFile file;
  final bool isDark;
  final Color card, sub;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const _AttachmentTile({
    required this.file,
    required this.isDark,
    required this.card,
    required this.sub,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05), blurRadius: 8)
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: file.isImage
                  ? _ImagePreview(path: file.path)
                  : _DocPreview(file: file, sub: sub),
            ),
          ),
          // Delete button
          Positioned(
            top: 6,
            right: 6,
            child: GestureDetector(
              onTap: onDelete,
              child: Container(
                width: 24,
                height: 24,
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

class _ImagePreview extends StatelessWidget {
  final String path;
  const _ImagePreview({required this.path});

  @override
  Widget build(BuildContext context) {
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, __, ___) => const Center(
        child: Icon(Icons.broken_image_rounded, color: Colors.grey, size: 32),
      ),
    );
  }
}

class _DocPreview extends StatelessWidget {
  final AttachedFile file;
  final Color sub;
  const _DocPreview({required this.file, required this.sub});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;
    switch (file.extension.toLowerCase()) {
      case 'pdf':
        icon = Icons.picture_as_pdf_rounded;
        color = Colors.redAccent;
        break;
      case 'doc':
      case 'docx':
        icon = Icons.description_rounded;
        color = const Color(0xFF2B579A);
        break;
      default:
        icon = Icons.insert_drive_file_rounded;
        color = Colors.grey;
    }

    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 36),
          const SizedBox(height: 6),
          Text(
            file.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: sub),
          ),
        ],
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────
class _EmptyAttachments extends StatelessWidget {
  final Color sub;
  final VoidCallback onTap;
  const _EmptyAttachments({required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40),
        decoration: BoxDecoration(
          color: const Color(0xFF00AEEF).withOpacity(0.05),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFF00AEEF).withOpacity(0.15),
            width: 1.5,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFF00AEEF).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add_rounded,
                  color: Color(0xFF00AEEF), size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              'Aucun fichier joint',
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: sub),
            ),
            const SizedBox(height: 4),
            Text(
              'Appuyez pour ajouter la garantie\nou un document',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: sub),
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
  final Color fg, sub;
  final bool mono;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.fg,
    required this.sub,
    this.mono = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF00AEEF)),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(fontSize: 10, color: sub, letterSpacing: 0.3)),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: fg,
                fontFamily: mono ? 'monospace' : null,
                letterSpacing: mono ? 1.0 : 0,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─── Source Option ────────────────────────────────────────────────────────────
class _SourceOption extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label, sub;
  final VoidCallback onTap;

  const _SourceOption({
    required this.icon,
    required this.color,
    required this.label,
    required this.sub,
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
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: isDark ? Colors.white : const Color(0xFF1A1A2E))),
                Text(sub,
                    style: TextStyle(fontSize: 12, color: Colors.grey[500])),
              ],
            ),
            const Spacer(),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: Colors.grey[400]),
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
        child: InteractiveViewer(
          child: Image.file(File(path)),
        ),
      ),
    );
  }
}