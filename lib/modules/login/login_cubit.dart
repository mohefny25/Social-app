import 'dart:async';
import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/modules/login/login_states.dart';

class LoginCubit extends Cubit<LoginStates>{
  LoginCubit() :super(LoginInitialState()) ;
  static LoginCubit get(context)=>BlocProvider.of(context);


void loginUser({
    required String email,
    required String password
}){
  emit(LoginLoadingState());


  FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email, password: password).then(
          (value){
            if(!isClosed) {

              emit(LoginSuccessState(value.user?.uid??"No user ID"));

            }
            if (kDebugMode) {
              if (kDebugMode) {
                print({value.user?.email}.toString());
              }
            }
            if (kDebugMode) {
              log({value.user?.uid}.toString());
            }

          }).catchError((error){
            if(!isClosed ){

              emit(LoginErrorState(error.toString()));
            }
  });

}
bool passwordVisible=true;
IconData suffix= Icons.visibility;
void changePasswordVisibility(){
  passwordVisible=!passwordVisible;
  suffix = passwordVisible?Icons.visibility:Icons.visibility_off;
  emit(ChangePasswordVisibilityState());


}

}