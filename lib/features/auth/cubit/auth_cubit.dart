import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:erp_system/core/network/http_client.dart';
import 'package:erp_system/features/auth/cubit/auth_state.dart';
import 'package:erp_system/features/auth/data/auth_repository.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repo) : super(const AuthInitial());
  final AuthRepository _repo;

  Future<void> checkSession() async {
    emit(const AuthLoading());
    try {
      final loggedIn = await _repo.isLoggedIn();
      if (loggedIn) {
        final admin = await _repo.getProfile();
        emit(AuthSuccess(admin));
      } else {
        emit(const AuthLoggedOut());
      }
    } catch (_) {
      emit(const AuthLoggedOut());
    }
  }

  Future<void> login({required String email, required String password}) async {
    emit(const AuthLoading());
    try {
      final admin = await _repo.login(email: email, password: password);
      emit(AuthSuccess(admin));
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    } on NetworkException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      await _repo.signup(name: name, email: email, password: password);
      emit(
        const AuthSignupSuccess(
          'تم إنشاء الحساب بنجاح! يمكنك تسجيل الدخول الآن.',
        ),
      );
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    } on NetworkException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    emit(const AuthLoggedOut());
  }
}
