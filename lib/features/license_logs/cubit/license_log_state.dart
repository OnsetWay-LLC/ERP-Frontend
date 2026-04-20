import 'package:equatable/equatable.dart';
import 'package:erp_system/features/license_logs/data/license_log_repository.dart';
import 'package:erp_system/features/admins/data/admin_repository.dart';

abstract class LicenseLogState extends Equatable {
  const LicenseLogState();
  @override List<Object?> get props => [];
}

class LicenseLogInitial extends LicenseLogState { const LicenseLogInitial(); }
class LicenseLogLoading  extends LicenseLogState { const LicenseLogLoading(); }

class LicenseLogLoaded extends LicenseLogState {
  final List<LicenseLog> items;
  final PaginationMeta   meta;
  final String?          actionFilter;
  const LicenseLogLoaded({required this.items, required this.meta, this.actionFilter});
  @override List<Object?> get props => [items, meta, actionFilter];
}

class LicenseLogError extends LicenseLogState {
  final String message;
  const LicenseLogError(this.message);
  @override List<Object?> get props => [message];
}
