import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:erp_system/core/network/http_client.dart';
import 'package:erp_system/features/admins/cubit/admins_state.dart';
import 'package:erp_system/features/admins/data/admin_repository.dart';

class AdminsCubit extends Cubit<AdminsState> {
  AdminsCubit(this._repo) : super(const AdminsInitial());
  final AdminsRepository _repo;

  int     _page   = 1;
  String? _search;

  Future<void> loadList({int page = 1, String? search}) async {
    _page   = page;
    _search = search;
    emit(const AdminsLoading());
    try {
      final result = await _repo.list(page: page, search: search);
      emit(AdminsLoaded(items: result.items, meta: result.meta));
    } on HttpClientException catch (e) {
      emit(AdminsError(e.message));
    } catch (e) {
      emit(AdminsError(e.toString()));
    }
  }

  Future<void> refresh() => loadList(page: _page, search: _search);

  Future<void> createAdmin({
    required String name,
    required String email,
    required String password,
    required String role,
    bool isActive = true,
  }) async {
    emit(const AdminsLoading());
    try {
      await _repo.create(name: name, email: email, password: password, role: role, isActive: isActive);
      emit(const AdminsActionSuccess('تم إنشاء المشرف بنجاح'));
    } on HttpClientException catch (e) {
      emit(AdminsError(e.message));
    } catch (e) {
      emit(AdminsError(e.toString()));
    }
  }

  Future<void> updateAdmin(int id, Map<String, dynamic> body) async {
    emit(const AdminsLoading());
    try {
      await _repo.update(id, body);
      emit(const AdminsActionSuccess('تم تحديث المشرف بنجاح'));
    } on HttpClientException catch (e) {
      emit(AdminsError(e.message));
    } catch (e) {
      emit(AdminsError(e.toString()));
    }
  }

  Future<void> deleteAdmin(int id) async {
    emit(const AdminsLoading());
    try {
      await _repo.delete(id);
      emit(const AdminsActionSuccess('تم حذف المشرف بنجاح'));
    } on HttpClientException catch (e) {
      emit(AdminsError(e.message));
    } catch (e) {
      emit(AdminsError(e.toString()));
    }
  }
}
