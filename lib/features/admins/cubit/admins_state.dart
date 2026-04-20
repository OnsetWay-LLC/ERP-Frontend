import 'package:equatable/equatable.dart';
import 'package:erp_system/features/admins/data/admin_repository.dart';
import 'package:erp_system/features/auth/data/auth_repository.dart';

abstract class AdminsState extends Equatable {
  const AdminsState();
  @override List<Object?> get props => [];
}

class AdminsInitial  extends AdminsState { const AdminsInitial(); }
class AdminsLoading  extends AdminsState { const AdminsLoading(); }
class AdminsLoaded   extends AdminsState {
  final List<AdminModel> items;
  final PaginationMeta   meta;
  const AdminsLoaded({required this.items, required this.meta});
  @override List<Object?> get props => [items, meta.currentPage];
}
class AdminsError    extends AdminsState {
  final String message;
  const AdminsError(this.message);
  @override List<Object?> get props => [message];
}
class AdminsActionSuccess extends AdminsState {
  final String message;
  const AdminsActionSuccess(this.message);
  @override List<Object?> get props => [message];
}
