import 'package:equatable/equatable.dart';
import 'package:erp_system/features/client_requests/data/client_request_repository.dart';
import 'package:erp_system/features/admins/data/admin_repository.dart';

abstract class ClientRequestState extends Equatable {
  const ClientRequestState();
  @override List<Object?> get props => [];
}

class ClientRequestInitial extends ClientRequestState { const ClientRequestInitial(); }
class ClientRequestLoading  extends ClientRequestState { const ClientRequestLoading(); }

class ClientRequestLoaded extends ClientRequestState {
  final List<ClientRequest> items;
  final PaginationMeta      meta;
  final String?             search;
  final String?             statusFilter;
  const ClientRequestLoaded({required this.items, required this.meta, this.search, this.statusFilter});
  @override List<Object?> get props => [items, meta, search, statusFilter];
}

class ClientRequestActionSuccess extends ClientRequestState {
  final String message;
  const ClientRequestActionSuccess(this.message);
  @override List<Object?> get props => [message];
}

class ClientRequestError extends ClientRequestState {
  final String message;
  const ClientRequestError(this.message);
  @override List<Object?> get props => [message];
}
