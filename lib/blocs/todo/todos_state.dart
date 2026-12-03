part of 'todos_bloc.dart';

enum TodoStatus { initial, loading, loaded, error }

class TodoState extends Equatable {
  TodoState({
    this.status = TodoStatus.initial,
    this.todos = const [],
    this.error = '',
  });

  final TodoStatus status;
  final List<Todo> todos;
  final String error;

  int get done => todos.where((t) => t.completed).length;
  int get total => todos.length;
  double get inprogress => total == 0 ? 0 : done / total;

  TodoState copyWith({TodoStatus? status, List<Todo>? todos, String? error}) =>
      TodoState(
        status: status ?? this.status,
        todos: todos ?? this.todos,
        error: error ?? this.error,
      );

  List<Object?> get props => [status, todos, error];
}
