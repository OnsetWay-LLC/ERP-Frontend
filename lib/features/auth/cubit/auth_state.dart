import 'package:equatable/equatable.dart';
import 'package:erp_system/features/auth/data/auth_repository.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override List<Object?> get props => [];
}

class AuthInitial    extends AuthState { const AuthInitial(); }
class AuthLoading    extends AuthState { const AuthLoading(); }
class AuthSuccess    extends AuthState {
  final AdminModel admin;
  const AuthSuccess(this.admin);
  @override List<Object?> get props => [admin.id];
}
class AuthLoggedOut  extends AuthState { const AuthLoggedOut(); }
class AuthError      extends AuthState {
  final String message;
  const AuthError(this.message);
  @override List<Object?> get props => [message];
}
class AuthSignupSuccess extends AuthState {
  final String message;
  const AuthSignupSuccess(this.message);
  @override List<Object?> get props => [message];
}