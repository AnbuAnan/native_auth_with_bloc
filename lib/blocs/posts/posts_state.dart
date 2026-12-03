part of 'posts_bloc.dart';

enum PostStatus{initial, loading, loaded, error}


class PostsState extends Equatable{
  const PostsState({ this.status = PostStatus.initial,this.posts = const [], this.error = ''});

  final PostStatus status;
  final List<Post> posts;
  final String error;

  PostsState copyWith({PostStatus? status, List<Post>? posts,String? error}) => PostsState(
    status: status ?? this.status,
    posts: posts ?? this.posts,
    error: error ?? this.error,
  );
  
  @override
  List<Object?> get props => [status, posts, error];

}