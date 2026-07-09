import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ── Models ─────────────────────────────────────────────────────────────────────

/// Status of a single service (e.g. "ZTE") for the logged-in user.
/// status is one of: not_activated | pending | approved
class ServiceStatus {
  final String code;
  final String status;

  const ServiceStatus({required this.code, required this.status});

  factory ServiceStatus.fromJson(Map<String, dynamic> j) => ServiceStatus(
        code: j['code'] as String,
        status: j['status'] as String,
      );

  bool get isApproved => status == 'approved';
  bool get isPending => status == 'pending';
  bool get isNotActivated => status == 'not_activated';
}

/// The global app account. Login no longer returns wilaya/phone (those
/// lived on the old PDV-specific login) — they're null until we wire a
/// dedicated "my ZTE profile" endpoint. Kept nullable so existing screens
/// that read user?.wilaya / user?.phone still compile.
class AppUser {
  final int id;
  final String name;
  final String username; // = phone number, used as login
  final int partnerId;
  final List<ServiceStatus> services;
  final String? wilaya;
  final String? phone;

  const AppUser({
    required this.id,
    required this.name,
    required this.username,
    required this.partnerId,
    required this.services,
    this.wilaya,
    this.phone,
  });

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as int,
        name: j['name'] as String,
        username: j['username'] as String,
        partnerId: j['partner_id'] as int,
        services: (j['services'] as List<dynamic>? ?? [])
            .map((e) => ServiceStatus.fromJson(e as Map<String, dynamic>))
            .toList(),
        wilaya: j['wilaya'] as String?,
        phone: j['phone'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'partner_id': partnerId,
        'services': services
            .map((s) => {'code': s.code, 'status': s.status})
            .toList(),
        'wilaya': wilaya,
        'phone': phone,
      };

  /// Convenience lookup, e.g. user.serviceStatus('ZTE')
  ServiceStatus? serviceStatus(String code) {
    for (final s in services) {
      if (s.code == code) return s;
    }
    return null;
  }
}

/// Old name kept as an alias so existing screens (PDVUser? _user, etc.)
/// keep compiling without a mass rename. New code should use AppUser.
typedef PDVUser = AppUser;

class AuthResult {
  final String accessToken;
  final AppUser user;

  const AuthResult({required this.accessToken, required this.user});
}

class PDVBonusLine {
  final String date;
  final String? imei;
  final String productName;
  final double bonusAmount;

  const PDVBonusLine({
    required this.date,
    this.imei,
    required this.productName,
    required this.bonusAmount,
  });

  factory PDVBonusLine.fromJson(Map<String, dynamic> j) => PDVBonusLine(
        date: j['date'] as String? ?? '',
        imei: j['imei'] as String?,
        productName: j['product_name'] as String? ?? '',
        bonusAmount: (j['bonus_amount'] as num?)?.toDouble() ?? 0.0,
      );
}

class PDVBonusHistory {
  final List<PDVBonusLine> lines;
  final double totalBonus;
  final int count;

  const PDVBonusHistory({
    required this.lines,
    required this.totalBonus,
    required this.count,
  });

  factory PDVBonusHistory.fromJson(Map<String, dynamic> j) => PDVBonusHistory(
        lines: (j['history'] as List<dynamic>? ?? [])
            .map((e) => PDVBonusLine.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalBonus: (j['total_bonus'] as num?)?.toDouble() ?? 0.0,
        count: j['count'] as int? ?? 0,
      );
}

class PDVRedemptionLine {
  final String date;
  final String operator;
  final String phone;
  final double amount;

  const PDVRedemptionLine({
    required this.date,
    required this.operator,
    required this.phone,
    required this.amount,
  });

  factory PDVRedemptionLine.fromJson(Map<String, dynamic> j) => PDVRedemptionLine(
        date: j['date'] as String? ?? '',
        operator: j['operator'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        amount: (j['amount'] as num?)?.toDouble() ?? 0.0,
      );
}

class PDVRedemptionHistory {
  final List<PDVRedemptionLine> lines;
  final double totalRedeemed;
  final int count;

  const PDVRedemptionHistory({
    required this.lines,
    required this.totalRedeemed,
    required this.count,
  });

  factory PDVRedemptionHistory.fromJson(Map<String, dynamic> j) => PDVRedemptionHistory(
        lines: (j['history'] as List<dynamic>? ?? [])
            .map((e) => PDVRedemptionLine.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalRedeemed: (j['total_redeemed'] as num?)?.toDouble() ?? 0.0,
        count: j['count'] as int? ?? 0,
      );
}

class PDVImeiStats {
  final int count;
  final double totalBonus;

  const PDVImeiStats({required this.count, required this.totalBonus});
}

class PDVBalance {
  final double earnedTotal;
  final double redeemedTotal;
  final double balance;

  const PDVBalance({
    required this.earnedTotal,
    required this.redeemedTotal,
    required this.balance,
  });

  factory PDVBalance.fromJson(Map<String, dynamic> j) => PDVBalance(
        earnedTotal: (j['earned_total'] as num?)?.toDouble() ?? 0.0,
        redeemedTotal: (j['redeemed_total'] as num?)?.toDouble() ?? 0.0,
        balance: (j['balance'] as num?)?.toDouble() ?? 0.0,
      );
}

// ── Service ───────────────────────────────────────────────────────────────────

class AuthService {
  // Change this to your machine's LAN IP when testing on a physical device.
  // Use 10.0.2.2 for Android emulator, or localhost for web/iOS simulator.

  static const String _baseUrl = 'http://localhost:8000/api';
  // static const String _baseUrl = 'http://10.0.2.2:8000/api';

  static const String _tokenKey = 'app_token';
  static const String _userKey = 'app_user';

  // ── Register (global) ───────────────────────────────────────────────────

  /// Global signup: name + phone (= login) + password.
  Future<String> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    final uri = Uri.parse('$_baseUrl/auth/register');
    final body = {'name': name, 'phone': phone, 'password': password};

    final response = await http
        .post(uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body))
        .timeout(const Duration(seconds: 15));

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 201 && json['success'] == true) {
      return json['message'] as String? ?? 'Compte créé avec succès !';
    }

    throw Exception(_extractDetail(json, 'Erreur lors de la création du compte.'));
  }

  // ── Login (global) ──────────────────────────────────────────────────────

  Future<AuthResult> login({
    required String username,
    required String password,
  }) async {
    final uri = Uri.parse('$_baseUrl/auth/login');

    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'username': username, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      final token = json['access_token'] as String;
      final user = AppUser.fromJson(json['user'] as Map<String, dynamic>);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      await _saveUser(user);

      return AuthResult(accessToken: token, user: user);
    }

    if (response.statusCode == 429) {
      throw Exception('Trop de tentatives. Réessayez plus tard.');
    }

    throw Exception(_extractDetail(json, 'Identifiants invalides.'));
  }

  // ── Activation service ZTE ──────────────────────────────────────────────

  Future<String> activateZte({
    String? storeName,
    required String wilaya,
    String? address,
  }) async {
    final uri = Uri.parse('$_baseUrl/services/zte/activate');
    final headers = await authHeaders;

    final response = await http
        .post(
          uri,
          headers: headers,
          body: jsonEncode({
            if (storeName != null && storeName.isNotEmpty) 'store_name': storeName,
            'wilaya': wilaya,
            if (address != null && address.isNotEmpty) 'address': address,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200 && json['success'] == true) {
      return json['message'] as String? ?? 'Demande envoyée.';
    }

    throw Exception(_extractDetail(json, "Erreur lors de l'activation."));
  }

  // ── Profil (rafraîchit le statut des services, ex: après activation) ─────

  /// Re-reads the user's profile — and crucially their `services` status —
  /// from the backend, without needing the password again. Call this after
  /// [activateZte] (status becomes "pending"), and from the pending screen's
  /// "Vérifier le statut" button (status may have flipped to "approved").
  Future<AppUser> refreshProfile() async {
    final uri = Uri.parse('$_baseUrl/auth/me');
    final headers = await authHeaders;

    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 15));

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      throw Exception(_extractDetail(json, 'Impossible de charger le profil.'));
    }

    // /auth/me now returns {access_token, user} just like /auth/login —
    // the token must be replaced too, not just the cached user object,
    // otherwise require_zte_pdv keeps rejecting requests with the old
    // token's stale "pending" claim even after approval.
    final token = json['access_token'] as String;
    final user = AppUser.fromJson(json['user'] as Map<String, dynamic>);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await _saveUser(user);

    return user;
  }

  // ── Scan IMEI ────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> scanImei({
    required String imei,
    required String warrantyPhotoBase64,
    String? warrantyFilename,
  }) async {
    final uri = Uri.parse('$_baseUrl/services/zte/scan');
    final headers = await authHeaders;

    final response = await http
        .post(
          uri,
          headers: headers,
          body: jsonEncode({
            'imei': imei,
            'photo': warrantyPhotoBase64,
            if (warrantyFilename != null) 'photo_filename': warrantyFilename,
          }),
        )
        .timeout(const Duration(seconds: 30));

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      return json;
    }

    throw Exception(_extractDetail(json, "Erreur lors du scan de l'IMEI."));
  }

  // ── IMEI list ────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getImeis({String? statut}) async {
    final query = (statut == null || statut == 'all') ? '' : '?statut=$statut';
    final uri = Uri.parse('$_baseUrl/services/zte/imeis$query');
    final headers = await authHeaders;

    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 15));

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      throw Exception(_extractDetail(json, 'Impossible de charger les IMEIs.'));
    }

    return List<Map<String, dynamic>>.from(json['imeis'] as List);
  }

  Future<PDVImeiStats> getImeiStats() async {
    final uri = Uri.parse('$_baseUrl/services/zte/imeis?statut=all');
    final headers = await authHeaders;

    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Impossible de charger les statistiques.');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return PDVImeiStats(
      count: json['count'] as int? ?? 0,
      totalBonus: (json['total_bonus'] as num?)?.toDouble() ?? 0.0,
    );
  }

  // ── Balance & redeem ─────────────────────────────────────────────────────

  Future<PDVBonusHistory> getBonusHistory() async {
    final uri = Uri.parse('$_baseUrl/services/zte/bonus-history');
    final headers = await authHeaders;

    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 15));

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      throw Exception(_extractDetail(json, "Impossible de charger l'historique des bonus."));
    }

    return PDVBonusHistory.fromJson(json);
  }

  Future<PDVRedemptionHistory> getRedemptionHistory() async {
    final uri = Uri.parse('$_baseUrl/services/zte/redemption-history');
    final headers = await authHeaders;

    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 15));

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      throw Exception(_extractDetail(json, "Impossible de charger l'historique des recharges."));
    }

    return PDVRedemptionHistory.fromJson(json);
  }

  Future<PDVBalance> getBalance() async {
    final uri = Uri.parse('$_baseUrl/services/zte/balance');
    final headers = await authHeaders;

    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 15));

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      throw Exception(_extractDetail(json, 'Impossible de charger le solde.'));
    }

    return PDVBalance.fromJson(json);
  }

  Future<double> redeem({
    required String operatorId,
    required String phone,
    required double amount,
  }) async {
    final uri = Uri.parse('$_baseUrl/services/zte/redeem');
    final headers = await authHeaders;

    final response = await http
        .post(
          uri,
          headers: headers,
          body: jsonEncode({
            'operator': operatorId,
            'phone': phone,
            'amount': amount,
          }),
        )
        .timeout(const Duration(seconds: 20));

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      throw Exception(_extractDetail(json, 'Erreur lors de la recharge.'));
    }

    return (json['new_balance'] as num).toDouble();
  }

  // ── Garantie ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> getWarranty(String imei) async {
    final uri = Uri.parse('$_baseUrl/services/zte/imeis/$imei/warranty');
    final headers = await authHeaders;

    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 404) return null;

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      throw Exception(_extractDetail(json, 'Impossible de charger la garantie.'));
    }

    return json; // {photo_base64, filename}
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<AppUser?> getStoredUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null) return null;
    return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> _saveUser(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<bool> isLoggedIn() async => (await getToken()) != null;

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  Future<Map<String, String>> get authHeaders async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  String _extractDetail(Map<String, dynamic> json, String fallback) {
    final detail = json['detail'];
    if (detail == null) return fallback;
    return detail is String ? detail : detail.toString();
  }
}