import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:bloc_with_native_auth/models/post.dart';
import 'package:bloc_with_native_auth/repositories/post_repository.dart';
import 'package:equatable/equatable.dart';

part 'posts_event.dart';
part 'posts_state.dart';


class PostsBloc extends Bloc<PostEvent, PostsState>{
  PostsBloc(this._postRepo) :super(const PostsState()){
    on<PostsFetched>(_onFetched,transformer: droppable());
    on<PostsRefreshed>(_onRefreshed,transformer: restartable());
  }

final PostRepository _postRepo;

  Future<void> _onFetched(PostsFetched event, Emitter<PostsState> emit) async{
    emit(state.copyWith(status: PostStatus.loading));
    try{
      final data = await _postRepo.getPosts();
      emit(state.copyWith(status: PostStatus.loaded,posts: data));

    }catch(e){
      emit(state.copyWith(status: PostStatus.error,error: e.toString()));
    }
  }



  Future<void> _onRefreshed(PostsRefreshed event, Emitter<PostsState> emit) async{
    emit(state.copyWith(status: PostStatus.loading));
    try{
      final data = await _postRepo.getPosts();
      emit(state.copyWith(status: PostStatus.loaded,posts: data));

    }catch(e){
      emit(state.copyWith(status: PostStatus.error,error: e.toString()));
    }
  }
}