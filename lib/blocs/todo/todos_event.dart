part of 'todos_bloc.dart';

sealed class TodoEvent extends Equatable{
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

class TodoFetched extends TodoEvent{}

class TodoToggle extends TodoEvent{
  const TodoToggle(this.id);
  final int id;

  @override
  List<Object?> get props => [id];
}

class TodoAdded extends TodoEvent{
  const TodoAdded(this.title);
  final String title;

  @override
  List<Object?> get props => [title];
}

class TodoUpdated extends TodoEvent{
  const TodoUpdated(this.id, this.title);
  final int id;
  final String title;

  @override
  List<Object?> get props => [id, title];
}

class TodoDeleted extends TodoEvent{
  const TodoDeleted(this.id);
  final int id;

  @override
  List<Object?> get props => [id];
}
