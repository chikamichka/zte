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

  const PDVUser({
    required this.id,
    required this.name,
    required this.username,
    required this.partnerId,
    required this.type,
    this.wilaya,
  });

  factory PDVUser.fromJson(Map<String, dynamic> j) => PDVUser(
        id: j['id'] as int,
        name: j['name'] as String,
        username: j['username'] as String,
        partnerId: j['partner_id'] as int,
        type: j['type'] as String,
        wilaya: j['wilaya'] as String?,
      );
}

class AuthResult {
  final String accessToken;
  final PDVUser user;

  const AuthResult({required this.accessToken, required this.user});
}

class PDVImeiStats {
  final int count;
  final double totalBonus;

  const PDVImeiStats({required this.count, required this.totalBonus});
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