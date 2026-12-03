part of 'user_bloc.dart';

enum userStatus{initial, loading, loaded, error}

class UserState extends Equatable{

const UserState({this.status = userStatus.initial, this.users = const [],this.error = ''});

  final userStatus status;
  final List<Appuser> users;
  final String error;


  UserState copyWith({userStatus? status, List<Appuser>? users, String? error}) => UserState(
    status: status ?? this.status,
    users: users ?? this.users,
    error:  error ?? this.error
  );

  @override
  List<Object?> get props => [status,users,error];
}