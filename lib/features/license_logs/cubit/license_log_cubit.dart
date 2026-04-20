import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:erp_system/core/network/http_client.dart';
import 'package:erp_system/features/license_logs/cubit/license_log_state.dart';
import 'package:erp_system/features/license_logs/data/license_log_repository.dart';

class LicenseLogCubit extends Cubit<LicenseLogState> {
  LicenseLogCubit(this._repo) : super(const LicenseLogInitial());
  final LicenseLogRepository _repo;

  int?    _licenseId;
  String? _actionFilter;
  int     _page = 1;

  Future<void> load({int page = 1, int? licenseId, String? action}) async {
    _page         = page;
    _licenseId    = licenseId;
    _actionFilter = action;
    emit(const LicenseLogLoading());
    try {
      final result = await _repo.list(page: page, licenseId: licenseId, action: action);
      emit(LicenseLogLoaded(items: result.items, meta: result.meta, actionFilter: action));
    } on ApiException catch (e) {
      emit(LicenseLogError(e.message));
    } on NetworkException catch (e) {
      emit(LicenseLogError(e.message));
    } catch (e) {
      emit(LicenseLogError(e.toString()));
    }
  }

  Future<void> refresh() => load(page: _page, licenseId: _licenseId, action: _actionFilter);
}
