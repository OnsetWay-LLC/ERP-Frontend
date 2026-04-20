import 'package:erp_system/core/network/http_client.dart';
import 'package:erp_system/features/setup/cubit/setup_state.dart';
import 'package:erp_system/features/setup/data/setup_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SetupCubit extends Cubit<SetupState> {
  SetupCubit(this._repo) : super(const SetupInitial());
  final SetupRepository _repo;

  int _page = 1;
  String? _search;
  String? _deviceType;
  String? _installationStatus;

  Future<void> loadList({
    int page = 1,
    String? search,
    String? deviceType,
    String? installationStatus,
  }) async {
    _page = page;
    _search = search;
    _deviceType = deviceType;
    _installationStatus = installationStatus;
    emit(const SetupLoading());
    try {
      final result = await _repo.list(
        page: page,
        search: search,
        deviceType: deviceType,
        installationStatus: installationStatus,
      );
      emit(SetupLoaded(items: result.items, meta: result.meta));
    } on HttpClientException catch (e) {
      emit(SetupError(e.message));
    } catch (e) {
      emit(SetupError(e.toString()));
    }
  }

  Future<void> refresh() => loadList(
    page: _page,
    search: _search,
    deviceType: _deviceType,
    installationStatus: _installationStatus,
  );

  /// Create a new client installation.
  /// [serverPort] is received as String from the text field — converted to int here.
  Future<void> createSetup({
    required int licenseRequestId,
    required String masterDeviceName,
    required String serverHost,
    required String serverPort, // String from TextField → int conversion below
    required String databaseName,
    required String databaseUsername,
    required String databasePassword,
    required String backendPath,
    required String installationStatus,
    String? installedAt,
  }) async {
    emit(const SetupLoading());
    try {
      await _repo.create(
        licenseRequestId: licenseRequestId,
        masterDeviceName: masterDeviceName,
        serverHost: serverHost,
        serverPort: int.tryParse(serverPort) ?? 0,
        databaseName: databaseName,
        databaseUsername: databaseUsername,
        databasePassword: databasePassword,
        backendPath: backendPath,
        installationStatus: installationStatus,
        installedAt: (installedAt?.isNotEmpty == true) ? installedAt : null,
      );
      emit(const SetupActionSuccess('تم إنشاء الإعداد بنجاح'));
      await loadList(page: 1);
    } on HttpClientException catch (e) {
      emit(SetupError(e.message));
    } catch (e) {
      emit(SetupError(e.toString()));
    }
  }

  Future<void> updateSetup(int id, Map<String, dynamic> body) async {
    emit(const SetupLoading());
    try {
      await _repo.update(id, body);
      emit(const SetupActionSuccess('تم تحديث الإعداد بنجاح'));
      await loadList(
        page: _page,
        search: _search,
        deviceType: _deviceType,
        installationStatus: _installationStatus,
      );
    } on HttpClientException catch (e) {
      emit(SetupError(e.message));
    } catch (e) {
      emit(SetupError(e.toString()));
    }
  }
}
