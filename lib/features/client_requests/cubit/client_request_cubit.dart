import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:erp_system/core/network/http_client.dart';
import 'package:erp_system/features/client_requests/cubit/client_request_state.dart';
import 'package:erp_system/features/client_requests/data/client_request_repository.dart';

class ClientRequestCubit extends Cubit<ClientRequestState> {
  ClientRequestCubit(this._repo) : super(const ClientRequestInitial());
  final ClientRequestRepository _repo;

  String? _search;
  String? _statusFilter;
  int     _page = 1;

  Future<void> load({int page = 1, String? search, String? statusFilter}) async {
    _page        = page;
    _search      = search;
    _statusFilter = statusFilter;
    emit(const ClientRequestLoading());
    try {
      final result = await _repo.list(page: page, search: search, status: statusFilter);
      emit(ClientRequestLoaded(items: result.items, meta: result.meta, search: search, statusFilter: statusFilter));
    } on ApiException catch (e) {
      emit(ClientRequestError(e.message));
    } on NetworkException catch (e) {
      emit(ClientRequestError(e.message));
    } catch (e) {
      emit(ClientRequestError(e.toString()));
    }
  }

  Future<void> refresh() => load(page: _page, search: _search, statusFilter: _statusFilter);

  Future<void> create({
    required String companyName,
    required String ownerName,
    required String email,
    required String phone,
    required String status,
    required String requestedAt,
    String?         notes,
  }) async {
    emit(const ClientRequestLoading());
    try {
      await _repo.create(
        companyName: companyName, ownerName: ownerName, email: email,
        phone: phone, status: status, requestedAt: requestedAt, notes: notes,
      );
      emit(const ClientRequestActionSuccess('تم إنشاء الطلب بنجاح'));
      await load();
    } on ApiException catch (e) {
      emit(ClientRequestError(e.message));
    } on NetworkException catch (e) {
      emit(ClientRequestError(e.message));
    } catch (e) {
      emit(ClientRequestError(e.toString()));
    }
  }

  Future<void> update(int id, {
    String? companyName, String? ownerName, String? email, String? phone,
    String? status, String? notes, String? emailVerifiedAt,
  }) async {
    emit(const ClientRequestLoading());
    try {
      await _repo.update(id,
        companyName: companyName, ownerName: ownerName, email: email,
        phone: phone, status: status, notes: notes, emailVerifiedAt: emailVerifiedAt,
      );
      emit(const ClientRequestActionSuccess('تم تحديث الطلب بنجاح'));
      await load(page: _page, search: _search, statusFilter: _statusFilter);
    } on ApiException catch (e) {
      emit(ClientRequestError(e.message));
    } on NetworkException catch (e) {
      emit(ClientRequestError(e.message));
    } catch (e) {
      emit(ClientRequestError(e.toString()));
    }
  }

  Future<void> delete(int id) async {
    emit(const ClientRequestLoading());
    try {
      await _repo.delete(id);
      emit(const ClientRequestActionSuccess('تم حذف الطلب بنجاح'));
      await load(page: _page, search: _search, statusFilter: _statusFilter);
    } on ApiException catch (e) {
      emit(ClientRequestError(e.message));
    } on NetworkException catch (e) {
      emit(ClientRequestError(e.message));
    } catch (e) {
      emit(ClientRequestError(e.toString()));
    }
  }
}
