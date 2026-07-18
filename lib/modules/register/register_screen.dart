import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/layout/layout_screen.dart';
import 'package:social_app/modules/login/login_screen.dart';
import 'package:social_app/modules/register/register_cubit.dart';
import 'package:social_app/modules/register/register_states.dart';
import 'package:social_app/shared/cache_helper.dart';
import 'package:social_app/shared/components.dart';

import '../../shared/constants.dart';
import '../../shared/constants.dart' as Constants;

class RegisterScreen extends StatelessWidget {
  RegisterScreen({super.key});

  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  var formKey=GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RegisterCubit(),
      child: BlocConsumer<RegisterCubit, RegisterStates>(
        listener: (context, state) {
          if(state is CreateUserSuccessState){
            navigateToAndReplace(context, LayoutScreen());
          }
            if(state is RegisterErrorState){
              showSnakBar(context: context,
                  msg: state.error,
                  color: Colors.red);
            }
          if(state is CreateUserErrorState){
            showSnakBar(context: context,
                msg: state.error,
                color: Colors.red);
          }


          // TODO: implement listener
        },
        builder: (context, state) {
          RegisterCubit cubit =RegisterCubit.get(context);
          return Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("REGISTER", style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold
                    ),),
                    SizedBox(height: 5,),
                    Text("Register now", style: TextStyle(
                        color: Colors.grey
                    ),),
                    SizedBox(height: 20,),
                    defaultFormField(
                        controller: nameController,
                        type: TextInputType.text,
                        validate: (value) {
                          if (value.isEmpty || value == null) {
                            return "please enter your Nmae";
                          } return null;
                        },
                        label: "Name",
                        prefix: Icons.perm_identity),
                    SizedBox(height: 10,),
                    defaultFormField(
                        controller: emailController,
                        type: TextInputType.emailAddress,
                        validate: (value) {
                          if (value.isEmpty || value == null) {
                            return "please enter your Email";
                          } return null;
                        },
                        label: "Email",
                        prefix: Icons.email),
                    SizedBox(height: 10,),
                    defaultFormField(
                        controller: passwordController,
                        type: TextInputType.text,
                        validate: (value) {
                          if (value.isEmpty || value == null) {
                            return "please enter your Password";
                          } return null;
                        },
                        label: "Password",
                        isPasswordHidden: cubit.passwordVisibility,
                        suffix: cubit.suffix,
                        suffixPressed: (){
                          cubit.changePasswordVisibility();
                        },
                        prefix: Icons.lock),
                    SizedBox(height: 10,),
                    defaultFormField(
                        controller: phoneController,
                        type: TextInputType.text,
                        validate: (value) {
                          if (value.isEmpty || value == null) {
                            return "please enter your phone";
                          } return null;
                        },
                        label: "Phone",
                        prefix: Icons.phone),
                    SizedBox(height: 15,),
                    Center(child: defaultButton(function: (){
                      if(formKey.currentState!.validate()){
                        cubit.userRegister(
                            name: nameController.text,
                            email: emailController.text,
                            password: passwordController.text,
                            phone: phoneController.text);
                        cubit.testFirestoreConnection();


                      }


                    }, text: "Register"))
                
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
