import 'package:erp_system/constitem/const_url.dart';
import 'package:erp_system/core/network/http_client.dart';
import 'package:erp_system/core/utils/json_parse.dart';
import 'package:erp_system/features/admins/data/admin_repository.dart';

// ── Nested models ─────────────────────────────────────────────────────────────

class LogCreator {
  final int?   id;
  final String name;
  final String email;
  const LogCreator({this.id, required this.name, required this.email});
  factory LogCreator.fromJson(Map<String, dynamic> j) => LogCreator(
    id:    parseIntNullable(j['id']),
    name:  parseString(j['name']),
    email: parseString(j['email']),
  );
}

class LogLicense {
  final int    id;
  final String licenseType;
  final String status;
  final String durationType;
  final String? startsAt;
  final String? expiresAt;
  const LogLicense({
    required this.id,
    required this.licenseType,
    required this.status,
    required this.durationType,
    this.startsAt,
    this.expiresAt,
  });
  factory LogLicense.fromJson(Map<String, dynamic> j) => LogLicense(
    id:           parseInt(j['id']),
    licenseType:  parseString(j['license_type']),
    status:       parseString(j['status']),
    durationType: parseString(j['duration_type']),
    startsAt:     j['starts_at']?.toString(),
    expiresAt:    j['expires_at']?.toString(),
  );
}

class LogInstallation {
  final int    id;
  final String deviceType;
  final String deviceName;
  final String masterDeviceName;
  final String installationCode;
  const LogInstallation({
    required this.id,
    required this.deviceType,
    required this.deviceName,
    required this.masterDeviceName,
    required this.installationCode,
  });
  factory LogInstallation.fromJson(Map<String, dynamic> j) => LogInstallation(
    id:               parseInt(j['id']),
    deviceType:       parseString(j['device_type']),
    deviceName:       parseString(j['device_name']),
    masterDeviceName: parseString(j['master_device_name']),
    installationCode: parseString(j['installation_code']),
  );
}

// ── Main model ────────────────────────────────────────────────────────────────

class LicenseLog {
  final int              id;
  final int              licenseId;
  /// generated | sent | verified
  final String           action;
  final String           note;
  final String           createdAt;
  final LogCreator?      creator;
  final LogLicense?      license;
  final LogInstallation? installation;

  const LicenseLog({
    required this.id,
    required this.licenseId,
    required this.action,
    required this.note,
    required this.createdAt,
    this.creator,
    this.license,
    this.installation,
  });

  factory LicenseLog.fromJson(Map<String, dynamic> j) {
    final c = j['creator']     as Map<String, dynamic>?;
    final l = j['license']     as Map<String, dynamic>?;
    final i = j['installation'] as Map<String, dynamic>?;
    return LicenseLog(
      id:           parseInt(j['id']),
      licenseId:    parseInt(j['license_id']),
      action:       parseString(j['action']),
      note:         parseString(j['note']),
      createdAt:    parseString(j['created_at']),
      creator:      c != null ? LogCreator.fromJson(c) : null,
      license:      l != null ? LogLicense.fromJson(l) : null,
      installation: i != null ? LogInstallation.fromJson(i) : null,
    );
  }

  String get actionLabel => switch (action) {
    'generated' => 'تم التوليد',
    'sent'      => 'تم الإرسال',
    'verified'  => 'تم التحقق',
    _           => action,
  };
}

// ── Repository ────────────────────────────────────────────────────────────────

class LicenseLogRepository {
  LicenseLogRepository(this._http);
  final HttpClient _http;

  /// GET /api/central-dashboard/license-logs
  /// Supports: per_page, page, license_id, action
  Future<({List<LicenseLog> items, PaginationMeta meta})> list({
    int     page      = 1,
    int     perPage   = 10,
    int?    licenseId,
    String? action,
  }) async {
    final query = <String, dynamic>{'page': page, 'per_page': perPage};
    if (licenseId != null)                       query['license_id'] = licenseId;
    if (action    != null && action.isNotEmpty)  query['action']     = action;

    final data = await _http.getJson(ConstUrl.licenseLogs, query: query, auth: true);
    final items = (data['data'] as List)
        .map((e) => LicenseLog.fromJson(e as Map<String, dynamic>))
        .toList();
    final meta = PaginationMeta.fromJson(data['meta'] as Map<String, dynamic>? ?? {});
    return (items: items, meta: meta);
  }

  /// GET /api/central-dashboard/license-logs/{id}
  Future<LicenseLog> show(int id) async {
    final data = await _http.getJson('${ConstUrl.licenseLogs}/$id', auth: true);
    return LicenseLog.fromJson(data['data'] as Map<String, dynamic>);
  }
}
