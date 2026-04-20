import 'package:erp_system/core/network/http_client.dart';
import 'package:erp_system/constitem/const_url.dart';
import 'package:erp_system/core/utils/json_parse.dart';
import 'package:erp_system/features/auth/data/auth_repository.dart';

class PaginationMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const PaginationMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> j) => PaginationMeta(
    currentPage: parseInt(j['current_page'], 1),
    lastPage:    parseInt(j['last_page'],    1),
    perPage:     parseInt(j['per_page'],     10),
    total:       parseInt(j['total'],        0),
  );
}

class AdminsRepository {
  AdminsRepository(this._http);
  final HttpClient _http;

  /// GET /api/central-dashboard/admins
  /// Supports: page, search
  Future<({List<AdminModel> items, PaginationMeta meta})> list({int page = 1, String? search}) async {
    final query = <String, dynamic>{'page': page};
    if (search != null && search.isNotEmpty) query['search'] = search;
    final data = await _http.getJson(ConstUrl.admins, query: query, auth: true);
    final items = (data['data'] as List).map((e) => AdminModel.fromJson(e as Map<String, dynamic>)).toList();
    final meta  = PaginationMeta.fromJson(data['meta'] as Map<String, dynamic>? ?? {});
    return (items: items, meta: meta);
  }

  /// POST /api/central-dashboard/admins/store
  Future<AdminModel> create({
    required String name,
    required String email,
    required String password,
    required String role,
    bool isActive = true,
  }) async {
    final data = await _http.postJson(ConstUrl.adminsStore, auth: true, body: {
      'name': name, 'email': email, 'password': password,
      'password_confirmation': password, 'role': role, 'is_active': isActive,
    });
    return AdminModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// GET /api/central-dashboard/admins/{id}
  Future<AdminModel> show(int id) async {
    final data = await _http.getJson('${ConstUrl.admins}/$id', auth: true);
    return AdminModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// PUT /api/central-dashboard/admins/{id}
  Future<AdminModel> update(int id, Map<String, dynamic> body) async {
    final data = await _http.putJson('${ConstUrl.admins}/$id', auth: true, body: body);
    return AdminModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// DELETE /api/central-dashboard/admins/{id}
  Future<void> delete(int id) => _http.deleteJson('${ConstUrl.admins}/$id', auth: true);
}
