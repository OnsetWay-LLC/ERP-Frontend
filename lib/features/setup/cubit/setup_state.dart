import 'package:equatable/equatable.dart';
import 'package:erp_system/features/admins/data/admin_repository.dart';
import 'package:erp_system/features/setup/data/setup_repository.dart';


abstract class SetupState extends Equatable {
  const SetupState();
  @override List<Object?> get props => [];
}

class SetupInitial extends SetupState { const SetupInitial(); }
class SetupLoading extends SetupState { const SetupLoading(); }
class SetupLoaded  extends SetupState {
  final List<ClientInstallation> items;
  final PaginationMeta           meta;
  const SetupLoaded({required this.items, required this.meta});
  @override List<Object?> get props => [items.length, meta.currentPage];
}
class SetupActionSuccess extends SetupState {
  final String message;
  const SetupActionSuccess(this.message);
  @override List<Object?> get props => [message];
}
class SetupError extends SetupState {
  final String message;
  const SetupError(this.message);
  @override List<Object?> get props => [message];
}

