import 'package:bloc_with_native_auth/core/api_client.dart';
import 'package:bloc_with_native_auth/models/comment.dart';
import 'package:bloc_with_native_auth/models/post.dart';

class PostRepository {
  PostRepository(this._api);

  final ApiClient _api;


  Future<List<Post>> getPosts() async {
    final data = await _api.get('/posts') as List;
    return data.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList(); 

  }

  Future<Post> getPost(int postId) async {
    final data = await _api.get('/posts/$postId');
    return Post.fromJson(data);
  }


  Future<List<Comment>> getComments(int postId) async {
    final data = await _api.get('posts/$postId/comments') as List;
    return data.map((e) => Comment.fromJson(e as Map<String,dynamic>)).toList();
  }
}