import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ── Models ─────────────────────────────────────────────────────────────────────

class PDVUser {
  final int id;
  final String name;
  final String username;
  final int partnerId;
  final String type;
  final String? wilaya;
  final String? phone;

  const PDVUser({
    required this.id,
    required this.name,
    required this.username,
    required this.partnerId,
    required this.type,
    this.wilaya,
    this.phone,
  });

  factory PDVUser.fromJson(Map<String, dynamic> j) => PDVUser(
        id: j['id'] as int,
        name: j['name'] as String,
        username: j['username'] as String,
        partnerId: j['partner_id'] as int,
        type: j['type'] as String,
        wilaya: j['wilaya'] as String?,
        phone: j['phone'] as String?,
      );
}

class AuthResult {
  final String accessToken;
  final PDVUser user;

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
  static const String _tokenKey = 'pdv_token';

  // static const String _baseUrl = 'http://10.0.2.2:8000/api';
  // static const String _tokenKey = 'pdv_token';

  static const String _userKey  = 'pdv_user';

  // ── Register ─────────────────────────────────────────────────────────────

  /// Returns the message from the server on success, throws on failure.
  Future<String> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? address,
    String? wilaya,
  }) async {
    final uri = Uri.parse('$_baseUrl/pdv/register');
    final body = {
      'name': name,
      'email': email,
      'password': password,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
      if (address != null && address.isNotEmpty) 'address': address,
      if (wilaya != null && wilaya.isNotEmpty) 'wilaya': wilaya,
    };

    final response = await http
        .post(uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body))
        .timeout(const Duration(seconds: 15));

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 201 && json['success'] == true) {
      return json['message'] as String? ??
          'Compte créé ! En attente de validation admin.';
    }

    // Forward the server error message
    final detail = json['detail'] ?? 'Erreur lors de la création du compte.';
    throw Exception(detail);
  }

  // ── Login ─────────────────────────────────────────────────────────────────

  Future<AuthResult> login({
    required String username,
    required String password,
  }) async {
    final uri = Uri.parse('$_baseUrl/pdv/login');

    // The backend uses OAuth2PasswordRequestForm (form-encoded, not JSON)
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
          body: {'username': username, 'password': password},
        )
        .timeout(const Duration(seconds: 15));

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      final token = json['access_token'] as String;
      final user  = PDVUser.fromJson(json['user'] as Map<String, dynamic>);

      // Persist token and user info
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      await prefs.setString(_userKey, jsonEncode({
        'id': user.id,
        'name': user.name,
        'username': user.username,
        'partner_id': user.partnerId,
        'type': user.type,
        'wilaya': user.wilaya,
        'phone': user.phone,
      }));

      return AuthResult(accessToken: token, user: user);
    }

    if (response.statusCode == 429) {
      throw Exception('Trop de tentatives. Réessayez plus tard.');
    }

    final detail = json['detail'] ?? 'Identifiants invalides.';
    throw Exception(detail);
  }

  // ── Scan IMEI ────────────────────────────────────────────────────────────

  /// Submits a scanned IMEI + warranty photo (base64) to the backend.
  /// Returns the raw JSON map from `/pdv/scan` on success, throws on failure
  /// (e.g. invalid IMEI, already claimed by another PDV).
Future<Map<String, dynamic>> scanImei({
    required String imei,
    required String warrantyPhotoBase64,
    String? warrantyFilename,
  }) async {
    final uri = Uri.parse('$_baseUrl/pdv/scan');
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

    final detail = json['detail'] ?? "Erreur lors du scan de l'IMEI.";
    throw Exception(detail);
  }

  // ── IMEI list ────────────────────────────────────────────────────────────

  /// Fetches the PDV's scanned IMEIs as raw JSON maps.
  /// [statut] can be 'pending', 'claimed', or null/'all' for everything.
  Future<List<Map<String, dynamic>>> getImeis({String? statut}) async {
    final query = (statut == null || statut == 'all') ? '' : '?statut=$statut';
    final uri = Uri.parse('$_baseUrl/pdv/imeis$query');
    final headers = await authHeaders;

    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 15));

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      throw Exception(json['detail'] ?? 'Impossible de charger les IMEIs.');
    }

    return List<Map<String, dynamic>>.from(json['imeis'] as List);
  }

  // ── IMEI stats (for profile page) ───────────────────────────────────────────

  /// Fetches all IMEIs scanned by the logged-in PDV and returns aggregate
  /// stats (count + total bonus) as reported by the backend.
  Future<PDVImeiStats> getImeiStats() async {
    final uri = Uri.parse('$_baseUrl/pdv/imeis?statut=all');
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

  /// Fetches the PDV's real balance as computed by the backend
  /// (sum of confirmed bonuses minus everything already redeemed).
  /// Always call this instead of computing credit locally — the server
  /// is the only source of truth that survives app restarts.
  /// 
  /// Fetches the PDV's full bonus history (one line per activated IMEI),
  /// as tracked server-side in zte.pdv.bonus.line.
  Future<PDVBonusHistory> getBonusHistory() async {
    final uri = Uri.parse('$_baseUrl/pdv/bonus-history');
    final headers = await authHeaders;

    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 15));

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      throw Exception(json['detail'] ?? "Impossible de charger l'historique des bonus.");
    }

    return PDVBonusHistory.fromJson(json);
  }

  Future<PDVRedemptionHistory> getRedemptionHistory() async {
  final uri = Uri.parse('$_baseUrl/pdv/redemption-history');
  final headers = await authHeaders;

  final response = await http
      .get(uri, headers: headers)
      .timeout(const Duration(seconds: 15));

  final json = jsonDecode(response.body) as Map<String, dynamic>;

  if (response.statusCode != 200) {
    throw Exception(json['detail'] ?? "Impossible de charger l'historique des recharges.");
  }

  return PDVRedemptionHistory.fromJson(json);
 }
  Future<PDVBalance> getBalance() async {
    final uri = Uri.parse('$_baseUrl/pdv/balance');
    final headers = await authHeaders;

    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 15));

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      throw Exception(json['detail'] ?? 'Impossible de charger le solde.');
    }

    return PDVBalance.fromJson(json);
  }

  /// Performs an operator top-up: debits the PDV's balance server-side and
  /// returns the fresh balance. Throws (e.g. insufficient balance) if the
  /// backend rejects it — nothing is deducted locally until this succeeds.
  Future<double> redeem({
    required String operatorId,
    required String phone,
    required double amount,
  }) async {
    final uri = Uri.parse('$_baseUrl/pdv/redeem');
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
      throw Exception(json['detail'] ?? 'Erreur lors de la recharge.');
    }

    return (json['new_balance'] as num).toDouble();
  }

  // ── Garantie ─────────────────────────────────────────────────────────────

  /// Fetches the garantie (photo or document) saved server-side in Odoo for
  /// a given IMEI (`image_garentie`, base64-encoded). The scan flow only
  /// keeps the locally-picked file in memory for the current session, so
  /// this is what restores the garantie preview after an app restart —
  /// call it whenever an [ImeiEntry] doesn't already carry one.
  /// Returns `null` if no garantie is on file for this IMEI (404).
  Future<Map<String, dynamic>?> getWarranty(String imei) async {
    final uri = Uri.parse('$_baseUrl/pdv/imeis/$imei/warranty');
    final headers = await authHeaders;

    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 404) return null;

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      throw Exception(json['detail'] ?? 'Impossible de charger la garantie.');
    }

    return json; // {photo_base64, filename}
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<PDVUser?> getStoredUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null) return null;
    return PDVUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<bool> isLoggedIn() async => (await getToken()) != null;

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  /// Convenience: auth header for authenticated requests.
  Future<Map<String, String>> get authHeaders async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}