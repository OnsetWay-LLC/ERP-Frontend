import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:erp_system/core/network/http_client.dart';
import 'package:erp_system/features/activation/cubit/activation_state.dart';
import 'package:erp_system/features/activation/data/activation_repository.dart';

class ActivationCubit extends Cubit<ActivationState> {
  ActivationCubit(this._repo) : super(const ActivationInitial());
  final ActivationRepository _repo;

  // ── License Requests ──────────────────────────────────────────────────────

  int?    _reqPage;
  String? _reqSearch;
  String? _reqStatus;

  Future<void> loadRequests({int page = 1, String? search, String? status}) async {
    _reqPage   = page;
    _reqSearch = search;
    _reqStatus = status;
    emit(const ActivationLoading());
    try {
      final result = await _repo.getLicenseRequests(page: page, search: search, status: status);
      emit(ActivationRequestsLoaded(result.items, result.meta));
    } on HttpClientException catch (e) {
      emit(ActivationError(e.message));
    } catch (e) {
      emit(ActivationError(e.toString()));
    }
  }

  Future<void> refreshRequests() =>
      loadRequests(page: _reqPage ?? 1, search: _reqSearch, status: _reqStatus);

  // ── Licenses ──────────────────────────────────────────────────────────────

  int?    _licPage;
  String? _licStatus;
  String? _licType;

  Future<void> loadLicenses({
    int     page        = 1,
    String? status,
    String? licenseType,
    int?    licenseRequestId,
  }) async {
    _licPage   = page;
    _licStatus = status;
    _licType   = licenseType;
    emit(const ActivationLoading());
    try {
      final result = await _repo.getLicenses(
        page:            page,
        status:          status,
        licenseType:     licenseType,
        licenseRequestId: licenseRequestId,
      );
      emit(ActivationLicensesLoaded(result.items, result.meta));
    } on HttpClientException catch (e) {
      emit(ActivationError(e.message));
    } catch (e) {
      emit(ActivationError(e.toString()));
    }
  }

  Future<void> refreshLicenses() =>
      loadLicenses(page: _licPage ?? 1, status: _licStatus, licenseType: _licType);

  // ── Generate new activation token ─────────────────────────────────────────

  Future<void> generate({
    required int    licenseRequestId,
    required int    clientInstallationId,
    required String durationType,
    required int    generatedBy,
  }) async {
    emit(const ActivationLoading());
    try {
      final token = await _repo.generateActivator(
        licenseRequestId:     licenseRequestId,
        clientInstallationId: clientInstallationId,
        durationType:         durationType,
        generatedBy:          generatedBy,
      );
      emit(ActivationTokenGenerated(token));
    } on HttpClientException catch (e) {
      emit(ActivationError(e.message));
    } catch (e) {
      emit(ActivationError(e.toString()));
    }
  }

  // ── Send token (body: license_id + activation_token) ─────────────────────

  Future<void> sendToken({
    required int    licenseId,
    required String activationToken,
  }) async {
    emit(const ActivationLoading());
    try {
      final result = await _repo.sendToken(
        licenseId:       licenseId,
        activationToken: activationToken,
      );
      emit(ActivationTokenSent(result));
    } on HttpClientException catch (e) {
      emit(ActivationError(e.message));
    } catch (e) {
      emit(ActivationError(e.toString()));
    }
  }

  // ── Verify token (body: client_installation_id + email + activation_token) ─

  Future<void> verifyToken({
    required int    clientInstallationId,
    required String email,
    required String activationToken,
  }) async {
    emit(const ActivationLoading());
    try {
      final result = await _repo.verifyToken(
        clientInstallationId: clientInstallationId,
        email:                email,
        activationToken:      activationToken,
      );
      emit(ActivationTokenVerified(result));
    } on HttpClientException catch (e) {
      emit(ActivationError(e.message));
    } catch (e) {
      emit(ActivationError(e.toString()));
    }
  }

  // ── Generate renewal ──────────────────────────────────────────────────────

  Future<void> generateRenewal({
    required int    licenseRequestId,
    required int    clientInstallationId,
    required String durationType,
    required int    generatedBy,
  }) async {
    emit(const ActivationLoading());
    try {
      final token = await _repo.generateRenewal(
        licenseRequestId:     licenseRequestId,
        clientInstallationId: clientInstallationId,
        durationType:         durationType,
        generatedBy:          generatedBy,
      );
      emit(ActivationRenewalGenerated(token));
    } on HttpClientException catch (e) {
      emit(ActivationError(e.message));
    } catch (e) {
      emit(ActivationError(e.toString()));
    }
  }
}