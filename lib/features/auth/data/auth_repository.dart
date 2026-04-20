import 'package:erp_system/core/network/http_client.dart';
import 'package:erp_system/core/storage/token_helper.dart';
import 'package:erp_system/constitem/const_url.dart';
import 'package:erp_system/core/utils/json_parse.dart';



class AdminModel {
  final int    id;
  final String name;
  final String email;
  final String role;
  final bool   isActive;

  const AdminModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
  });

  factory AdminModel.fromJson(Map<String, dynamic> j) => AdminModel(
    id:       parseInt(j['id']),
    name:     parseString(j['name']),
    email:    parseString(j['email']),
    role:     parseString(j['role']),
    isActive: parseBool(j['is_active']),
  );

  String get roleLabel {
    switch (role) {
      case 'onsetwayadmin': return 'Super Admin';
      case 'support_admin': return 'Support Admin';
      default: return role;
    }
  }
}

class AuthRepository {
  AuthRepository(this._http);
  final HttpClient _http;

  /// POST /api/central-dashboard/auth/login
  Future<AdminModel> login({required String email, required String password}) async {
    final data = await _http.postJson(
      ConstUrl.login,
      body: {'email': email, 'password': password},
    );
    final adminJson = data['data']['admin'] as Map<String, dynamic>;
    final token     = parseString(data['data']['token']);
    final role      = parseString(adminJson['role']);

    await TokenHelper.instance.saveSession(token: token, role: role);
    return AdminModel.fromJson(adminJson);
  }

  /// GET /api/central-dashboard/auth/me
  Future<AdminModel> getProfile() async {
    final data = await _http.getJson(ConstUrl.me, auth: true);
    return AdminModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /api/central-dashboard/setup/first-admin
  /// Body: { name, email, password, role }
  Future<AdminModel> signup({
    required String name,
    required String email,
    required String password,
    String role = 'super_admin',
  }) async {
    final data = await _http.postJson(
      ConstUrl.firstAdmin,
      body: {'name': name, 'email': email, 'password': password, 'role': role},
    );
    return AdminModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<void> logout() => TokenHelper.instance.clear();

  Future<bool> isLoggedIn() async {
    final t = await TokenHelper.instance.read();
    return t != null && t.isNotEmpty;
  }
}
