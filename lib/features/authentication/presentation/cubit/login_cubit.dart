import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:social_app/core/utils/app_logger.dart';
import 'package:social_app/features/authentication/data/repo/auth_repository.dart';
import 'package:social_app/features/authentication/presentation/cubit/login_states.dart';

class LoginCubit extends Cubit<LoginStates> {
  LoginCubit({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository(),
        super(LoginInitialState());

  final AuthRepository _authRepository;

  static LoginCubit get(context) => BlocProvider.of(context);

  Future<void> loginUser({
    required String email,
    required String password,
  }) async {
    emit(LoginLoadingState());
    try {
      final uId = await _authRepository.login(email: email, password: password);
      if (!isClosed) {
        emit(LoginSuccessState(uId));
      }
    } catch (error) {
      AppLogger.error('loginUser failed', error: error);
      if (!isClosed) {
        emit(LoginErrorState(error.toString()));
      }
    }
  }

  bool passwordVisible = true;
  IconData suffix = Icons.visibility;

  void changePasswordVisibility() {
    passwordVisible = !passwordVisible;
    suffix = passwordVisible ? Icons.visibility : Icons.visibility_off;
    emit(ChangePasswordVisibilityState());
  }
}
