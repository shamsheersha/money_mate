import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moneymate_mt/core/constant/app_strings.dart';
import 'package:moneymate_mt/data/datasources/local_storage.dart';
import 'package:moneymate_mt/logic/blocs/auth/auth_event.dart';
import 'package:moneymate_mt/logic/blocs/auth/auth_state.dart';
import 'package:moneymate_mt/utils/validators.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<CheckAuthStatus>(_onCheckAuthStatus);
  }

  Future<void> _onCheckAuthStatus(CheckAuthStatus event, Emitter<AuthState> emit) async {
    final isLoggedIn = await LocalStorage.getLoginStatus();
    if (isLoggedIn) {
      emit(AuthAuthenticated());
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLoginRequested(LoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    
    try {
      final allUsers = await LocalStorage.getAllUsers();
      final userData = allUsers[event.email];

      if (userData != null && userData['password'] == event.password) {
        await LocalStorage.setCurrentUser(event.email);
        await LocalStorage.setLoginStatus(true);
        emit(AuthSuccess(AppStrings.loginSuccess));
      } else {
        emit(AuthError(AppStrings.invalidCredentials));
      }
    } catch (e) {
      emit(AuthError('${AppStrings.loginFailed}: ${e.toString()}'));
    }
  }

  Future<void> _onRegisterRequested(RegisterRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    
    try {
      if (!Validators.isValidEmail(event.email)) {
        emit(AuthError(AppStrings.invalidEmail));
        return;
      }
      
      if (!Validators.isValidPassword(event.password)) {
        emit(AuthError(AppStrings.passwordTooShort));
        return;
      }

      final allUsers = await LocalStorage.getAllUsers();
      if (allUsers.containsKey(event.email)) {
        emit(AuthError(AppStrings.userExists));
        return;
      }

      await LocalStorage.saveUserData(event.name, event.email, event.password);
      await LocalStorage.setLoginStatus(true);
      
      emit(AuthSuccess(AppStrings.registrationSuccess));
    } catch (e) {
      emit(AuthError('${AppStrings.registrationFailed}: ${e.toString()}'));
    }
  }

  Future<void> _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) async {
    await LocalStorage.clearCurrentUser();
    emit(AuthUnauthenticated());
  }
}