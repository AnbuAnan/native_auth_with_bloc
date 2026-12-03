import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

class Post extends Equatable{

  const Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
  
  });

  final int id;
  final int userId;
  final String title;
  final String body;

  factory Post.fromJson(Map<String, dynamic> json) => Post(
    id: json["id"], userId: json["userId"], title: json["title"], body: json["body"]);

    @override
    List<Object?> get props =>[id, userId, title, body];
}