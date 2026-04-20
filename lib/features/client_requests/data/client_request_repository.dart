import 'package:erp_system/constitem/const_url.dart';
import 'package:erp_system/core/network/http_client.dart';
import 'package:erp_system/core/utils/json_parse.dart';
import 'package:erp_system/features/admins/data/admin_repository.dart';

// ── Model ─────────────────────────────────────────────────────────────────────

class ClientRequest {
  final int     id;
  final String  companyName;
  final String  ownerName;
  final String  email;
  final String  phone;
  /// pending | email_verified | activated
  final String  status;
  final String? notes;
  final String? emailVerifiedAt;
  final String  requestedAt;
  final String  createdAt;
  final String  updatedAt;

  const ClientRequest({
    required this.id,
    required this.companyName,
    required this.ownerName,
    required this.email,
    required this.phone,
    required this.status,
    this.notes,
    this.emailVerifiedAt,
    required this.requestedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ClientRequest.fromJson(Map<String, dynamic> j) => ClientRequest(
    id:              parseInt(j['id']),
    companyName:     parseString(j['company_name']),
    ownerName:       parseString(j['owner_name']),
    email:           parseString(j['email']),
    phone:           parseString(j['phone']),
    status:          parseString(j['status']),
    notes:           j['notes']?.toString(),
    emailVerifiedAt: j['email_verified_at']?.toString(),
    requestedAt:     parseString(j['requested_at']),
    createdAt:       parseString(j['created_at']),
    updatedAt:       parseString(j['updated_at']),
  );

  String get statusLabel => switch (status) {
    'pending'        => 'في الانتظار',
    'email_verified' => 'البريد مُفعّل',
    'activated'      => 'مُفعّل',
    _                => status,
  };
}

// ── Repository ────────────────────────────────────────────────────────────────

class ClientRequestRepository {
  ClientRequestRepository(this._http);
  final HttpClient _http;

  /// GET /api/central-dashboard/license-requests
  /// Supports: search, status (pending|email_verified|activated), per_page, page
  Future<({List<ClientRequest> items, PaginationMeta meta})> list({
    int     page    = 1,
    String? search,
    String? status,
    int     perPage = 10,
  }) async {
    final query = <String, dynamic>{'page': page, 'per_page': perPage};
    if (search != null && search.isNotEmpty) query['search'] = search;
    if (status != null && status.isNotEmpty) query['status'] = status;

    final data = await _http.getJson(ConstUrl.licenseRequests, query: query, auth: true);
    final items = (data['data'] as List)
        .map((e) => ClientRequest.fromJson(e as Map<String, dynamic>))
        .toList();
    final meta = PaginationMeta.fromJson(data['meta'] as Map<String, dynamic>? ?? {});
    return (items: items, meta: meta);
  }

  /// GET /api/central-dashboard/client-requests/{id}
  Future<ClientRequest> show(int id) async {
    final data = await _http.getJson('${ConstUrl.clientRequestBase}/$id', auth: true);
    return ClientRequest.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /api/central-dashboard/client-requests/store
  Future<ClientRequest> create({
    required String companyName,
    required String ownerName,
    required String email,
    required String phone,
    required String status,
    required String requestedAt,
    String?         notes,
  }) async {
    final body = <String, dynamic>{
      'company_name': companyName,
      'owner_name':   ownerName,
      'email':        email,
      'phone':        phone,
      'status':       status,
      'requested_at': requestedAt,
    };
    if (notes != null && notes.isNotEmpty) body['notes'] = notes;

    final data = await _http.postJson(ConstUrl.clientRequestStore, auth: true, body: body);
    return ClientRequest.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// PUT /api/central-dashboard/license-requests/{id}
  Future<ClientRequest> update(int id, {
    String? companyName,
    String? ownerName,
    String? email,
    String? phone,
    String? status,
    String? notes,
    String? emailVerifiedAt,
  }) async {
    final body = <String, dynamic>{};
    if (companyName     != null) body['company_name']      = companyName;
    if (ownerName       != null) body['owner_name']        = ownerName;
    if (email           != null) body['email']             = email;
    if (phone           != null) body['phone']             = phone;
    if (status          != null) body['status']            = status;
    if (notes           != null) body['notes']             = notes;
    if (emailVerifiedAt != null) body['email_verified_at'] = emailVerifiedAt;

    final data = await _http.putJson('${ConstUrl.licenseRequests}/$id', auth: true, body: body);
    return ClientRequest.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// DELETE /api/central-dashboard/license-requests/{id}
  Future<void> delete(int id) async {
    await _http.deleteJson('${ConstUrl.licenseRequests}/$id', auth: true);
  }
}
