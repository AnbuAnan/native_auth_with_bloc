import 'package:bloc_with_native_auth/core/api_client.dart';
import 'package:bloc_with_native_auth/models/appuser.dart';
import 'package:bloc_with_native_auth/models/post.dart';

class UserRepository {
  UserRepository(this._api);

  final ApiClient _api;

  Future<List<Appuser>> getAllUsers() async {
    final data = await _api.get('/users') as List;
    return data
        .map((e) => Appuser.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Appuser> getUser(int id) async {
    final data = await _api.get('/users/$id');
    return Appuser.fromJson(data);
  }

  Future<List<Post>> getUsersPosts(int userId) async {
    final data = await _api.get('/users/$userId/posts') as List;
    return data.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
  }
}
