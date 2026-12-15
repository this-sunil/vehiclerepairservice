part of 'auth_bloc.dart';

class AuthState extends Equatable {
  final AuthStatus? status;
  final String? msg;
  final AuthEntity? result;

  const AuthState({this.status, this.msg, this.result});

  factory AuthState.initial() {
    return AuthState(status: AuthStatus.initial);
  }

  AuthState copyWith({AuthStatus? status, String? msg, AuthEntity? result}) {
    return AuthState(
      status: status ?? this.status,
      msg: msg ?? this.msg,
      result: result ?? this.result,
    );
  }

  @override
  // TODO: implement props
  List<Object?> get props => [status, msg, result];
}
