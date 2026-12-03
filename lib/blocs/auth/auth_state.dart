part of 'auth_bloc.dart';

enum AuthStatus { unknown, unsupported, locked, authenticated, failed}

class AuthState extends Equatable{
  const AuthState({
    this.status = AuthStatus.unknown,
    this.message = '',
  });

  final AuthStatus status;
  final String message;

 AuthState copyWith ({AuthStatus? status, String? message}) => AuthState(
  status:  status ?? this.status,
  message: message ?? this.message,
 );

 @override
 List<Object?> get props => [status, message];

}