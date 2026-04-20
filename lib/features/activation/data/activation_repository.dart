import 'package:erp_system/core/network/http_client.dart';
import 'package:erp_system/constitem/const_url.dart';

// ── Latest License (embedded in LicenseRequest list) ─────────────────────────

import 'package:erp_system/core/utils/json_parse.dart';

// ── Latest License (embedded in LicenseRequest list) ─────────────────────────
class LatestLicense {
  final int     id;
  final String  durationType;
  final String  status;
  final String? expiresAt;

  const LatestLicense({
    required this.id,
    required this.durationType,
    required this.status,
    this.expiresAt,
  });

  factory LatestLicense.fromJson(Map<String, dynamic> j) => LatestLicense(
    id:           parseInt(j['id']),
    durationType: parseString(j['duration_type']),
    status:       parseString(j['status']),
    expiresAt:    j['expires_at']?.toString(),
  );
}

// ── License Request ───────────────────────────────────────────────────────────

class LicenseRequest {
  final int            id;
  final String         companyName;
  final String         ownerName;
  final String         username;
  final String         email;
  final String         status;
  final String         requestedAt;
  final LatestLicense? latestLicense;

  const LicenseRequest({
    required this.id,
    required this.companyName,
    required this.ownerName,
    required this.username,
    required this.email,
    required this.status,
    required this.requestedAt,
    this.latestLicense,
  });

  factory LicenseRequest.fromJson(Map<String, dynamic> j) {
    final ll = j['latest_license'];
    return LicenseRequest(
      id:            parseInt(j['id']),
      companyName:   parseString(j['company_name']),
      ownerName:     parseString(j['owner_name']),
      username:      parseString(j['username']),
      email:         parseString(j['email']),
      status:        parseString(j['status']),
      requestedAt:   parseString(j['requested_at']),
      latestLicense: ll is Map<String, dynamic> ? LatestLicense.fromJson(ll) : null,
    );
  }
}

// ── License Token (from generate) ────────────────────────────────────────────

class LicenseToken {
  final int    licenseId;
  final String activationToken;
  final String durationType;
  final String status;
  final String tokenExpiresAt;

  const LicenseToken({
    required this.licenseId,
    required this.activationToken,
    required this.durationType,
    required this.status,
    required this.tokenExpiresAt,
  });

  factory LicenseToken.fromJson(Map<String, dynamic> j) => LicenseToken(
    licenseId:       parseInt(j['license_id']),
    activationToken: parseString(j['activation_token']),
    durationType:    parseString(j['duration_type']),
    status:          parseString(j['status']),
    tokenExpiresAt:  parseString(j['token_expires_at']),
  );
}

// ── Renewal Token (from generate-renewal) ────────────────────────────────────

class RenewalToken {
  final int    licenseId;
  final int?   parentLicenseId;
  final String activationToken;
  final String licenseType;
  final String durationType;
  final String status;
  final String tokenExpiresAt;

  const RenewalToken({
    required this.licenseId,
    this.parentLicenseId,
    required this.activationToken,
    required this.licenseType,
    required this.durationType,
    required this.status,
    required this.tokenExpiresAt,
  });

  factory RenewalToken.fromJson(Map<String, dynamic> j) => RenewalToken(
    licenseId:       parseInt(j['license_id']),
    parentLicenseId: parseIntNullable(j['parent_license_id']),
    activationToken: parseString(j['activation_token']),
    licenseType:     parseString(j['license_type']),
    durationType:    parseString(j['duration_type']),
    status:          parseString(j['status']),
    tokenExpiresAt:  parseString(j['token_expires_at']),
  );
}

// ── License Model (from list/show) ───────────────────────────────────────────

class LicenseModel {
  final int     id;
  final int     licenseRequestId;
  final int?    clientInstallationId;
  final int?    parentLicenseId;
  /// initial | renewal
  final String  licenseType;
  final String  durationType;
  final String  status;            // generated | active | expired
  final String? activationTokenHint;
  final String? tokenExpiresAt;
  final String? startsAt;
  final String? expiresAt;
  final String? sentAt;
  final String? activatedAt;
  final String? usedAt;
  // nested
  final String  generatedByName;
  final String  ownerName;
  final String  ownerEmail;
  final String  ownerStatus;

  const LicenseModel({
    required this.id,
    required this.licenseRequestId,
    this.clientInstallationId,
    this.parentLicenseId,
    required this.licenseType,
    required this.durationType,
    required this.status,
    this.activationTokenHint,
    this.tokenExpiresAt,
    this.startsAt,
    this.expiresAt,
    this.sentAt,
    this.activatedAt,
    this.usedAt,
    required this.generatedByName,
    required this.ownerName,
    required this.ownerEmail,
    required this.ownerStatus,
  });

  factory LicenseModel.fromJson(Map<String, dynamic> j) {
    final by  = j['generated_by']   as Map<String, dynamic>?;
    final req = j['license_request'] as Map<String, dynamic>?;
    return LicenseModel(
      id:                   parseInt(j['id']),
      licenseRequestId:     parseInt(j['license_request_id']),
      clientInstallationId: parseIntNullable(j['client_installation_id']),
      parentLicenseId:      parseIntNullable(j['parent_license_id']),
      licenseType:          parseString(j['license_type']),
      durationType:         parseString(j['duration_type']),
      status:               parseString(j['status']),
      activationTokenHint:  j['activation_token_hint']?.toString(),
      tokenExpiresAt:       j['token_expires_at']?.toString(),
      startsAt:             j['starts_at']?.toString(),
      expiresAt:            j['expires_at']?.toString(),
      sentAt:               j['sent_at']?.toString(),
      activatedAt:          j['activated_at']?.toString(),
      usedAt:               j['used_at']?.toString(),
      generatedByName:      parseString(by?['name']),
      ownerName:            parseString(req?['owner_name']),
      ownerEmail:           parseString(req?['email']),
      ownerStatus:          parseString(req?['status']),
    );
  }
}

// ── Send / Verify responses ───────────────────────────────────────────────────

class SendTokenResult {
  final int    licenseId;
  final String email;
  final String status;
  final String sentAt;

  const SendTokenResult({
    required this.licenseId,
    required this.email,
    required this.status,
    required this.sentAt,
  });

  factory SendTokenResult.fromJson(Map<String, dynamic> j) => SendTokenResult(
    licenseId: parseInt(j['license_id']),
    email:     parseString(j['email']),
    status:    parseString(j['status']),
    sentAt:    parseString(j['sent_at']),
  );
}

class VerifyTokenResult {
  final int    licenseId;
  final String status;
  final String startsAt;
  final String expiresAt;
  final String email;

  const VerifyTokenResult({
    required this.licenseId,
    required this.status,
    required this.startsAt,
    required this.expiresAt,
    required this.email,
  });

  factory VerifyTokenResult.fromJson(Map<String, dynamic> j) => VerifyTokenResult(
    licenseId: parseInt(j['license_id']),
    status:    parseString(j['status']),
    startsAt:  parseString(j['starts_at']),
    expiresAt: parseString(j['expires_at']),
    email:     parseString(j['email']),
  );
}

// ── Repository ────────────────────────────────────────────────────────────────

class ActivationRepository {
  ActivationRepository(this._http);
  final HttpClient _http;

  /// GET /api/central-dashboard/license-requests
  /// Supports: page, search, status
  Future<({List<LicenseRequest> items, Map<String, dynamic> meta})> getLicenseRequests({
    int     page   = 1,
    String? search,
    String? status,
  }) async {
    final query = <String, dynamic>{'page': page};
    if (search != null && search.isNotEmpty) query['search'] = search;
    if (status != null && status.isNotEmpty) query['status'] = status;
    final data = await _http.getJson(ConstUrl.licenseRequests, query: query, auth: true);
    final list = data['data'];
    final items = (list is List)
        ? list.map((e) => LicenseRequest.fromJson(e as Map<String, dynamic>)).toList()
        : <LicenseRequest>[];
    return (items: items, meta: data['meta'] as Map<String, dynamic>? ?? {});
  }

  /// GET /api/central-dashboard/license-requests/{id}
  Future<LicenseRequest> getLicenseRequest(int id) async {
    final data = await _http.getJson('${ConstUrl.licenseRequests}/$id', auth: true);
    return LicenseRequest.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// GET /api/central-dashboard/licenses
  /// Filters: status (generated|active|expired), license_type (initial|renewal),
  ///          license_request_id, client_installation_id, per_page
  Future<({List<LicenseModel> items, Map<String, dynamic> meta})> getLicenses({
    int     page                = 1,
    int     perPage             = 10,
    String? status,
    String? licenseType,
    int?    licenseRequestId,
    int?    clientInstallationId,
  }) async {
    final query = <String, dynamic>{'page': page, 'per_page': perPage};
    if (status               != null) query['status']                 = status;
    if (licenseType          != null) query['license_type']           = licenseType;
    if (licenseRequestId     != null) query['license_request_id']     = licenseRequestId;
    if (clientInstallationId != null) query['client_installation_id'] = clientInstallationId;

    final data = await _http.getJson(ConstUrl.licenses, query: query, auth: true);
    final list = data['data'];
    final items = (list is List)
        ? list.map((e) => LicenseModel.fromJson(e as Map<String, dynamic>)).toList()
        : <LicenseModel>[];
    return (items: items, meta: data['meta'] as Map<String, dynamic>? ?? {});
  }

  /// GET /api/central-dashboard/licenses/{id}
  Future<LicenseModel> getLicense(int id) async {
    final data = await _http.getJson('${ConstUrl.licenses}/$id', auth: true);
    return LicenseModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /api/central-dashboard/licenses/generate
  Future<LicenseToken> generateActivator({
    required int    licenseRequestId,
    required int    clientInstallationId,
    required String durationType,
    required int    generatedBy,
  }) async {
    final data = await _http.postJson(ConstUrl.licenseGenerate, auth: true, body: {
      'license_request_id':     licenseRequestId,
      'client_installation_id': clientInstallationId,
      'duration_type':          durationType,
      'generated_by':           generatedBy,
    });
    return LicenseToken.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /api/central-dashboard/licenses/send-token
  Future<SendTokenResult> sendToken({
    required int    licenseId,
    required String activationToken,
  }) async {
    final data = await _http.postJson(ConstUrl.licenseSendToken, auth: true, body: {
      'license_id':       licenseId,
      'activation_token': activationToken,
    });
    return SendTokenResult.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /api/central-dashboard/licenses/verify-token
  Future<VerifyTokenResult> verifyToken({
    required int    clientInstallationId,
    required String email,
    required String activationToken,
  }) async {
    final data = await _http.postJson(ConstUrl.licenseVerifyToken, auth: true, body: {
      'client_installation_id': clientInstallationId,
      'email':                  email,
      'activation_token':       activationToken,
    });
    return VerifyTokenResult.fromJson(data['data'] as Map<String, dynamic>);
  }

  /// POST /api/central-dashboard/licenses/generate-renewal
  Future<RenewalToken> generateRenewal({
    required int    licenseRequestId,
    required int    clientInstallationId,
    required String durationType,
    required int    generatedBy,
  }) async {
    final data = await _http.postJson(ConstUrl.licenseGenerateRenewal, auth: true, body: {
      'license_request_id':     licenseRequestId,
      'client_installation_id': clientInstallationId,
      'duration_type':          durationType,
      'generated_by':           generatedBy,
    });
    return RenewalToken.fromJson(data['data'] as Map<String, dynamic>);
  }
}
