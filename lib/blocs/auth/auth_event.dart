part of 'auth_bloc.dart';

  sealed class AuthEvent extends Equatable{
    const AuthEvent();

    @override
    List<Object?> get props => [];

  }

  class AuthChecked extends AuthEvent{}

  class AuthRequest extends AuthEvent{}

  class AuthLoggedOut extends AuthEvent{}