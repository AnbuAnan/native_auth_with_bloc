import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:bloc_with_native_auth/models/appuser.dart';
import 'package:bloc_with_native_auth/repositories/user_repository.dart'; 
import 'package:equatable/equatable.dart';

part 'user_event.dart';
part 'user_state.dart';


class UserBloc extends Bloc<UserEvent, UserState>{
  UserBloc(this.userRepo):super(const UserState()){
    on<UserFetched>(_onFetched,transformer: droppable());
    on<UserRefreshed>(_onRefreshed,transformer: restartable());
  }

  final UserRepository userRepo;


  Future<void> _onFetched(UserFetched event, Emitter<UserState> emit) async {
    emit(state.copyWith(status: userStatus.loading));
    try{
      final data = await userRepo.getAllUsers();
      emit(state.copyWith(status: userStatus.loaded,users: data));
    }catch(e){
      emit(state.copyWith(status: userStatus.error,error: e.toString()));
    }
  }

  Future<void> _onRefreshed(UserRefreshed event, Emitter<UserState> emit) async {
    emit(state.copyWith(status: userStatus.loading));
    try{
      final data = await userRepo.getAllUsers();
      emit(state.copyWith(status: userStatus.loaded,users: data));
    }catch(e){
      emit(state.copyWith(status: userStatus.error,error: e.toString()));
    }
  }
}