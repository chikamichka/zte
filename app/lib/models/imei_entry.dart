/// Data models for IMEI entries and their attached files.
/// Extracted so every screen can import them without pulling in UI code.
library;

// ─── AttachedFile ─────────────────────────────────────────────────────────────
class AttachedFile {
  final String path;
  final String name;
  final String extension;
  final bool isImage;

  const AttachedFile({
    required this.path,
    required this.name,
    required this.extension,
    required this.isImage,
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

// ─── Mock seed data ────────────────────────────────────────────────────────────
final mockImeis = <ImeiEntry>[
  ImeiEntry(imei: '354678901234561', model: 'ZTE Blade V50',  status: 'confirmed', date: '17 mai 2026', bonus: '500'),
  ImeiEntry(imei: '354678901234562', model: 'ZTE Axon 60',    status: 'pending',   date: '17 mai 2026', bonus: '750'),
  ImeiEntry(imei: '354678901234563', model: 'ZTE Blade V50',  status: 'confirmed', date: '16 mai 2026', bonus: '500'),
  ImeiEntry(imei: '354678901234564', model: 'ZTE Nubia Z70',  status: 'rejected',  date: '15 mai 2026', bonus: '1000'),
  ImeiEntry(imei: '354678901234565', model: 'ZTE Axon 60',    status: 'confirmed', date: '14 mai 2026', bonus: '750'),
];