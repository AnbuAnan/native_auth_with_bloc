import 'package:bloc/bloc.dart';
import 'package:bloc_with_native_auth/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState>{
  AuthBloc(this._authRepo): super(const AuthState()){
    on<AuthChecked>(_onChecked);
    on<AuthRequest>(_onRequest);
    on<AuthLoggedOut>(_onLoggedOut);
  }

  final AuthRepository _authRepo;

  Future<void> _onChecked(AuthChecked event, Emitter<AuthState> emit) async{
    try{
      final canCheck = await _authRepo.canCheckBiomaetrics();
      if(!canCheck){
        emit(state.copyWith(status: AuthStatus.unsupported, message: 'Device does not support biometric / passcode auth.'));
        return;
      }
      final isEnrolled = await _authRepo.isEnrolled();
      if(!isEnrolled){
        emit(state.copyWith(status: AuthStatus.unsupported,message: 'No biometrics or device passcode enrolled.'));
        return;
      }
      emit(state.copyWith(status: AuthStatus.locked, message: 'App is locked.'));
    }catch (e){
      emit(state.copyWith(status: AuthStatus.failed, message: e.toString()));
    }
  }


  Future<void> _onRequest(AuthRequest event, Emitter<AuthState> emit) async{
  try{
    final isAuthenticated = await _authRepo.authenticate();
    if(isAuthenticated){
      emit(state.copyWith(status: AuthStatus.authenticated,message: 'Succesfully logged in'));
    }
    else{
      emit(state.copyWith(status: AuthStatus.failed,message: 'Authentication failed'));
    }
  }catch(e){
    emit(state.copyWith(status: AuthStatus.failed, message: e.toString()));
  }
  }

  Future<void> _onLoggedOut(AuthLoggedOut event,Emitter<AuthState> emit) async{
    emit(state.copyWith(status: AuthStatus.locked, message: 'App is locked'));
  }
}