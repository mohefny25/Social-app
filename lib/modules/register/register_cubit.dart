import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/core/utils/app_logger.dart';
import 'package:social_app/models/user_model.dart';
import 'package:social_app/modules/register/register_states.dart';

import '../../shared/cache_helper.dart';
import '../../shared/constants.dart' as constants;

class RegisterCubit extends Cubit<RegisterStates>{
  RegisterCubit():super(RegisterInitialState());
  static RegisterCubit get(context)=>BlocProvider.of(context);

  void userRegister({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    emit(RegisterLoadingState());

    try {
      final userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password
      );

      await userCreate(
          uId: userCredential.user?.uid ?? '0',
          name: name,
          email: email,
          phone: phone,
      );

    } catch (error) {
      if (!isClosed) {
        emit(RegisterErrorState(error.toString()));
      }
    }
  }

  Future<void> userCreate({
    required String uId,
    required String name,
    required String email,
    required String phone,


  }) async {
    try {
      UserModel model = UserModel(
          uId: uId,
          name: name,
          email: email,
          phone: phone,
          image: "https://thumbs.dreamstime.com/b/default-avatar-profile-icon-vector-social-media-user-photo-concept-285140929.jpg",
          cover: "https://i.pinimg.com/1200x/5a/61/8b/5a618b30dff5299509a3b94675ff547e.jpg",
          bio: "write your bio ..",
          isEmailVerified: false
      );

      await FirebaseFirestore.instance
          .collection('user')
          .doc(uId)
          .set(model.toMap(),SetOptions(merge: true));

      await CacheHelper.saveData(
        key: 'uId',
        value: uId,
      );
      constants.uId = uId;

      if (!isClosed) {
        emit(CreateUserSuccessState());
      }

    } catch (error, stackTrace) {
      AppLogger.error('userCreate failed', error: error, stackTrace: stackTrace);
      if (!isClosed) {
        emit(CreateUserErrorState(error.toString()));
      }
    }
  }

  bool passwordVisibility = true;
  IconData suffix = Icons.visibility;

  void changePasswordVisibility(){
    passwordVisibility = !passwordVisibility;
    suffix = passwordVisibility ? Icons.visibility : Icons.visibility_off;
    emit(ChangePasswordVisibilityState());
  }
}