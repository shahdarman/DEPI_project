abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}
class SignupSuccess extends AuthState {
  final Map<String, dynamic>? userData;
  SignupSuccess({this.userData});
}


class AuthSuccess extends AuthState {
  final Map<String, dynamic>? userData;
  AuthSuccess({this.userData});
}

class AuthFailure extends AuthState {
  final String message;
  AuthFailure(this.message);
}

class AuthLoggedOut extends AuthState {}