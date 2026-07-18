import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:social_app/core/utils/app_logger.dart';
import 'package:social_app/features/authentication/data/repo/auth_repository.dart';
import 'package:social_app/features/authentication/presentation/cubit/register_states.dart';
import 'package:social_app/core/cache/cache_helper.dart';
import 'package:social_app/core/constants/constants.dart' as constants;

class RegisterCubit extends Cubit<RegisterStates> {
  RegisterCubit({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository(),
        super(RegisterInitialState());

  final AuthRepository _authRepository;

  static RegisterCubit get(context) => BlocProvider.of(context);

  Future<void> userRegister({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    emit(RegisterLoadingState());
    try {
      final uId = await _authRepository.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );

      await CacheHelper.saveData(key: 'uId', value: uId);
      constants.uId = uId;

      if (!isClosed) {
        emit(CreateUserSuccessState());
      }
    } catch (error) {
      AppLogger.error('userRegister failed', error: error);
      if (!isClosed) {
        emit(RegisterErrorState(error.toString()));
      }
    }
  }

  bool passwordVisibility = true;
  IconData suffix = Icons.visibility;

  void changePasswordVisibility() {
    passwordVisibility = !passwordVisibility;
    suffix = passwordVisibility ? Icons.visibility : Icons.visibility_off;
    emit(ChangePasswordVisibilityState());
  }
}
