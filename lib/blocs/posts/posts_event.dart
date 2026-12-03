part of 'posts_bloc.dart';

sealed class PostEvent extends Equatable {
  const PostEvent();

  @override
  List<Object?> get props => [];
}

class PostsFetched extends PostEvent {}

class PostsRefreshed extends PostEvent {}
