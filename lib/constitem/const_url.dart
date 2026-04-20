class ConstUrl {
  // flutter run --dart-define=BASE_URL=http://192.168.1.131:5001
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://192.168.1.165:8000',
  );

   static const String login      = '/api/central-dashboard/auth/login';
  static const String me         = '/api/central-dashboard/auth/me';
  static const String firstAdmin = '/api/central-dashboard/setup/first-admin';

  // ── Admins ────────────────────────────────────────────────────────────────
  static const String admins      = '/api/central-dashboard/admins';
  static const String adminsStore = '/api/central-dashboard/admins/store';

  // ── License Requests (also used as Client Requests list/update/delete) ───
  static const String licenseRequests = '/api/central-dashboard/license-requests';

  // ── Client Requests (create + show) ──────────────────────────────────────
  static const String clientRequestStore = '/api/central-dashboard/client-requests/store';
  static const String clientRequestBase  = '/api/central-dashboard/client-requests';

  // ── Licenses ──────────────────────────────────────────────────────────────
  static const String licenses               = '/api/central-dashboard/licenses';
  static const String licenseGenerate        = '/api/central-dashboard/licenses/generate';
  static const String licenseSendToken       = '/api/central-dashboard/licenses/send-token';
  static const String licenseVerifyToken     = '/api/central-dashboard/licenses/verify-token';
  static const String licenseGenerateRenewal = '/api/central-dashboard/licenses/generate-renewal';

  // ── Client Installations ──────────────────────────────────────────────────
  static const String clientInstalls = '/api/central-dashboard/client-installations';

  // ── License Logs ──────────────────────────────────────────────────────────
  static const String licenseLogs = '/api/central-dashboard/license-logs';
}

