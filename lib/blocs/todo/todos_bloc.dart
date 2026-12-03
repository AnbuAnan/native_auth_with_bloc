import 'package:bloc/bloc.dart';
import 'package:bloc_with_native_auth/models/todo.dart';
import 'package:bloc_with_native_auth/repositories/todo_repository.dart';
import 'package:equatable/equatable.dart';

part 'todos_event.dart';
part 'todos_state.dart';

class TodosBloc extends Bloc<TodoEvent, TodoState>{

TodosBloc(this._todoRepo) : super(TodoState()){
  on<TodoFetched>(_onFetched);
  on<TodoToggle>(_onToggled);
  on<TodoAdded>(_onAdded);
  on<TodoUpdated>(_onUpdated);
  on<TodoDeleted>(_onDeleted);
}

  final TodoRepository _todoRepo;

  Future<void> _onFetched(TodoFetched e, Emitter<TodoState> emit) async {
    emit(state.copyWith(status:TodoStatus.loading));
     try {
      final todos = await _todoRepo.getTodos();
      emit(state.copyWith(status: TodoStatus.loaded, todos: todos));
    } catch (err) {
      emit(state.copyWith(status: TodoStatus.error, error: err.toString()));
    }
  }

  Future<void> _onToggled(TodoToggle e, Emitter<TodoState> emit) async {
    if(state.status != TodoStatus.loaded) return;
    await _todoRepo.toggleTodo(e.id);
    emit(state.copyWith(todos: await _todoRepo.getTodos()));
  }

  Future<void> _onAdded(TodoAdded e, Emitter<TodoState> emit) async {
    if(state.status != TodoStatus.loaded) return;
    await _todoRepo.addTodo(e.title);
    emit(state.copyWith(todos: await _todoRepo.getTodos()));
  }

  Future<void> _onUpdated(TodoUpdated e, Emitter<TodoState> emit) async {
    if(state.status != TodoStatus.loaded) return;
    await _todoRepo.updateTodo(e.id, e.title);
    emit(state.copyWith(todos: await _todoRepo.getTodos()));
  }

  Future<void> _onDeleted(TodoDeleted e, Emitter<TodoState> emit) async {
    if(state.status != TodoStatus.loaded) return;
    await _todoRepo.deleteTodo(e.id);
    emit(state.copyWith(todos: await _todoRepo.getTodos()));
  }
}
