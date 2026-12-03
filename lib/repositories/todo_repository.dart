import 'package:bloc_with_native_auth/models/todo.dart';
import 'package:hive/hive.dart';

class TodoRepository {
  TodoRepository(this._box);
  final Box<Map> _box;

  static const _seedTitles = [
    'Learn the Bloc event -> state loop',
    'Wire up a Repository for local storage',
    'Add pull-to-refresh to a list',
    'Style a Material 3 NavigationBar',
    'Persist data with Hive',
    'Ship the app to a device',
  ];

  Future<List<Todo>> getTodos() async {
    if (_box.isEmpty) await _seed();
    final todos = _box.values
        .map((m) => Todo.fromJson(Map<String, dynamic>.from(m)))
        .toList();
    todos.sort((a, b) => a.id.compareTo(b.id));
    return todos;
  }

  Future<Todo> addTodo(String title) async {
    final nextId = _box.isEmpty
        ? 1
        : _box.values.map((m) => m['id'] as int).reduce((a, b) => a > b ? a : b) + 1;
    final todo = Todo(id: nextId, userId: 1, title: title, completed: false);
    await _box.put(todo.id.toString(), todo.toJson());
    return todo;
  }

  Future<void> updateTodo(int id, String title) async {
    final raw = _box.get(id.toString());
    if (raw == null) return;
    final todo = Todo.fromJson(Map<String, dynamic>.from(raw));
    final updated = Todo(
      id: todo.id,
      userId: todo.userId,
      title: title,
      completed: todo.completed,
    );
    await _box.put(id.toString(), updated.toJson());
  }

  Future<void> deleteTodo(int id) async {
    await _box.delete(id.toString());
  }

  Future<void> toggleTodo(int id) async {
    final raw = _box.get(id.toString());
    if (raw == null) return;
    final todo = Todo.fromJson(Map<String, dynamic>.from(raw));
    await _box.put(id.toString(), todo.copyWith(completed: !todo.completed).toJson());
  }

  Future<void> _seed() async {
    for (var i = 0; i < _seedTitles.length; i++) {
      final todo = Todo(id: i + 1, userId: 1, title: _seedTitles[i], completed: false);
      await _box.put(todo.id.toString(), todo.toJson());
    }
  }
}
