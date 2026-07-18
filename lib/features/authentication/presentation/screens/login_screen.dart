
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/features/home/presentation/screens/layout_screen.dart';
import 'package:social_app/features/authentication/presentation/cubit/login_cubit.dart';
import 'package:social_app/features/authentication/presentation/cubit/login_states.dart';
import 'package:social_app/features/authentication/presentation/screens/register_screen.dart';
import 'package:social_app/core/cache/cache_helper.dart';
import 'package:social_app/core/widgets/components.dart';

class LoginScreen extends StatelessWidget {
   LoginScreen({super.key});
TextEditingController emailController= TextEditingController();
   TextEditingController passwordController= TextEditingController();
   var formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
  create: (context) => LoginCubit(),
  child: BlocConsumer<LoginCubit, LoginStates>(
  listener: (context, state) {
    if(state is LoginErrorState){
      showSnakBar(context:context,msg: state.error, color: Colors.red);
    }
    if(state is LoginSuccessState){
      CacheHelper.saveData(key: "uId", value: state.uId).then((value){
        navigateToAndReplace(context, const LayoutScreen());

      });

    }
  },
  builder: (context, state) {
    LoginCubit cubit =LoginCubit.get(context);
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text("login".toUpperCase(),style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 30
              ),),
              const SizedBox(height: 5,),
              const Text("Login now to communicate with friend",style: TextStyle(
                color: Colors.grey
              ),),
              const SizedBox(height: 10,),
              defaultFormField(
                  controller: emailController,
                  type: TextInputType.emailAddress,
                  validate: (value){
                    if(value.isEmpty || value == null){
                      return"Please enter the email";
                    }return null;
                  },
                  label: "Email",
                  prefix: Icons.email),
              const SizedBox(height: 10,),
              defaultFormField(
                maxLines: 1,
                  controller: passwordController,
                  type: TextInputType.text,
                  validate: (value){
                    if(value.isEmpty || value == null){
                      return"Please enter the password";
                    }return null;
                  },
                  label: "Password",
                  isPassword: true,
                  prefix: Icons.lock,
                  isPasswordHidden: cubit.passwordVisible,
                  suffix: cubit.suffix,
                  suffixPressed: (){
                    cubit.changePasswordVisibility();
                  }),
              const SizedBox(height: 10,),
              defaultButton(function: (){
                if(formKey.currentState!.validate()){
                  cubit.loginUser(
                      email: emailController.text,
                      password: passwordController.text);

                }
              }, text: "LOGIN"),
              Row(
                children: [
                  const Text("If you don't have an account "),
                  defaultTextButton(
                      onPressed: (){
                    navigateToAndReplace(context, RegisterScreen());
                  }, text: "Register now".toUpperCase())
                ],
              )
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
