/// Data models for IMEI entries and their attached files.
/// Extracted so every screen can import them without pulling in UI code.
library;

import 'dart:convert';
import 'dart:typed_data';

// ─── AttachedFile ─────────────────────────────────────────────────────────────
class AttachedFile {
  final String path;
  final String name;
  final String extension;
  final bool isImage;

  /// In-memory bytes for files that don't live on local disk — namely the
  /// garantie fetched back from Odoo (base64) via GET /pdv/imeis/{imei}/warranty.
  /// When this is set, [path] is empty and rendering must use Image.memory
  /// instead of Image.file.
  final Uint8List? bytes;

  const AttachedFile({
    required this.path,
    required this.name,
    required this.extension,
    required this.isImage,
    this.bytes,
  });

  factory AttachedFile.image(String path) {
    final name = path.split('/').last;
    final ext  = name.contains('.') ? name.split('.').last : 'jpg';
    return AttachedFile(path: path, name: name, extension: ext, isImage: true);
  }

  factory AttachedFile.fromPlatform(dynamic f) {
    final path = f.path as String;
    final name = f.name as String;
    final ext  = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    final isImage = ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext);
    return AttachedFile(path: path, name: name, extension: ext, isImage: isImage);
  }

  /// Rebuilds the garantie from the base64 payload returned by
  /// GET /pdv/imeis/{imei}/warranty. This is what lets the detail screen
  /// show the garantie again after an app restart, since the file picked
  /// at scan time only ever existed as a local path in memory.
  factory AttachedFile.fromBase64(String base64Data, String filename) {
    final ext = filename.contains('.') ? filename.split('.').last.toLowerCase() : '';
    final isImage = ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext);
    return AttachedFile(
      path: '',
      name: filename,
      extension: ext,
      isImage: isImage,
      bytes: base64Decode(base64Data),
    );
  }
}

// ─── ImeiEntry ────────────────────────────────────────────────────────────────
class ImeiEntry {
  final String imei;
  final String model;
  final String status;
  final String date;
  final String bonus;
  final List<AttachedFile> attachments;
  final AttachedFile? garantie;

  const ImeiEntry({
    required this.imei,
    required this.model,
    required this.status,
    required this.date,
    required this.bonus,
    this.attachments = const [],
    this.garantie,
  });

  /// Builds an entry from a backend JSON object — works for both the
  /// single-object response of POST /pdv/scan and each item in the
  /// GET /pdv/imeis list, since both share the same field names
  /// (imei, product_name, bonus_amount, activated, date_scan).
  ///
  /// NOTE: `status` is derived from `activated` rather than trusting the
  /// raw backend `status` field, since /pdv/scan and /pdv/imeis currently
  /// source it from two different Odoo fields that may not agree with the
  /// confirmed/pending/rejected values this app expects. Revisit once
  /// IMEI_BONUS_STATUS_FIELD's possible values are confirmed.
  factory ImeiEntry.fromJson(Map<String, dynamic> j) {
    final activated = j['activated'] == true;
    final bonus = (j['bonus_amount'] as num?)?.toDouble() ?? 0.0;
    final productName = (j['product_name'] as String?)?.trim();

    return ImeiEntry(
      imei:   j['imei'] as String? ?? '',
      model:  (productName != null && productName.isNotEmpty)
          ? productName
          : 'ZTE Device',
      status: activated ? 'confirmed' : 'pending',
      date:   _formatOdooDate(j['date_scan'] as String?),
      bonus:  bonus == bonus.roundToDouble()
          ? bonus.toInt().toString()
          : bonus.toString(),
    );
  }

  static String _formatOdooDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final d = DateTime.parse(raw);
      const months = [
        '', 'jan', 'fév', 'mar', 'avr', 'mai', 'juin',
        'juil', 'août', 'sep', 'oct', 'nov', 'déc',
      ];
      return '${d.day} ${months[d.month]} ${d.year}';
    } catch (_) {
      return raw;
    }
  }

  ImeiEntry copyWithFiles(List<AttachedFile> files) => ImeiEntry(
        imei: imei, model: model, status: status,
        date: date, bonus: bonus,
        attachments: files,
        garantie: garantie,
      );

  ImeiEntry copyWith({
    String? imei,
    String? model,
    String? status,
    String? date,
    String? bonus,
    List<AttachedFile>? attachments,
    AttachedFile? garantie,
  }) =>
      ImeiEntry(
        imei:        imei        ?? this.imei,
        model:       model       ?? this.model,
        status:      status      ?? this.status,
        date:        date        ?? this.date,
        bonus:       bonus       ?? this.bonus,
        attachments: attachments ?? this.attachments,
        garantie:    garantie    ?? this.garantie,
      );
}

// ─── Mock seed data (kept for reference / offline testing, no longer used
// by HomeScreen — see home_screen.dart which now fetches live data) ──────────
final mockImeis = <ImeiEntry>[
  ImeiEntry(imei: '354678901234561', model: 'ZTE Blade V50',  status: 'confirmed', date: '17 mai 2026', bonus: '500'),
  ImeiEntry(imei: '354678901234562', model: 'ZTE Axon 60',    status: 'pending',   date: '17 mai 2026', bonus: '750'),
  ImeiEntry(imei: '354678901234563', model: 'ZTE Blade V50',  status: 'confirmed', date: '16 mai 2026', bonus: '500'),
  ImeiEntry(imei: '354678901234564', model: 'ZTE Nubia Z70',  status: 'rejected',  date: '15 mai 2026', bonus: '1000'),
  ImeiEntry(imei: '354678901234565', model: 'ZTE Axon 60',    status: 'confirmed', date: '14 mai 2026', bonus: '750'),
];