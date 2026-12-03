import 'package:equatable/equatable.dart';

class Todo extends Equatable{

const Todo({
  required this.id,
  required this.userId,
  required this.title,
  required this.completed,
});

final int id;
final int userId;
final String title;
final bool completed;


Todo copyWith({bool? completed}) => Todo(
        id: id,
        userId: userId,
        title: title,
        completed: completed ?? this.completed,
      );

factory Todo.fromJson(Map<String, dynamic> json) => Todo(
  id: json["id"], userId: json["userId"], title: json["title"], completed: json["completed"]);

Map<String, dynamic> toJson() => {
  "id": id,
  "userId": userId,
  "title": title,
  "completed": completed,
};

  @override
  List<Object?> get props => [id, userId, title, completed];
}
