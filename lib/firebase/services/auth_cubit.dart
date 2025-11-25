import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_repo.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo _repo = AuthRepo();

  AuthCubit() : super(AuthInitial());

  Future<void> checkUserStatus() async {
    final user = _repo.currentUser;
    if (user != null) {
      final userData = await _repo.getUserData(user.uid);
      emit(AuthSuccess(userData: userData));
    } else {
      emit(AuthLoggedOut());
    }
  }

  Future<void> login(String email, String password) async {
    await _authenticate(() async {
      await _repo.login(email, password);
      final user = _repo.currentUser;
      if (user != null) {
        final userData = await _repo.getUserData(user.uid);
        emit(AuthSuccess(userData: userData));
      }
    });
  }

  Future<void> signup(String email, String password, String username) async {
    try {
      emit(AuthLoading());
      await _repo.signup(email, password, username);

      final user = _repo.currentUser;
      Map<String, dynamic>? userData;

      if (user != null) {
        userData = await _repo.getUserData(user.uid);
      }

      emit(SignupSuccess(userData: userData));
    } catch (e) {
      emit(AuthFailure(e.toString()));
      await Future.delayed(const Duration(seconds: 1));
      emit(AuthInitial());
    }
  }


  Future<void> logout() async {
    await _repo.logout();
    emit(AuthLoggedOut());
  }

  Future<void> resetPassword(String email) async {
    try {
      emit(AuthLoading());
      await _repo.sendPasswordReset(email);
      emit(AuthSuccess());
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> updatePassword(String newPassword) async {
    try {
      emit(AuthLoading());
      final user = _repo.currentUser;
      if (user != null) {
        await user.updatePassword(newPassword);
        emit(AuthSuccess());
      } else {
        emit(AuthFailure('User not authenticated.'));
      }
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> _authenticate(Future<void> Function() action) async {
    try {
      emit(AuthLoading());
      await action();
      if (state is! AuthSuccess) {
        emit(AuthSuccess());
      }
    } catch (e) {
      emit(AuthFailure(e.toString()));
      await Future.delayed(const Duration(seconds: 1));
      emit(AuthInitial());
    }
  }
}