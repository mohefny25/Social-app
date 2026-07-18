import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/core/utils/app_logger.dart';
import 'package:social_app/features/home/presentation/cubit/social_cubit.dart';
import 'package:social_app/features/home/presentation/cubit/social_states.dart';
import 'package:social_app/features/authentication/presentation/screens/login_screen.dart';
import 'package:social_app/features/posts/presentation/screens/new_post_screen.dart';
import 'package:social_app/core/cache/cache_helper.dart';
import 'package:social_app/core/widgets/components.dart';

class LayoutScreen extends StatefulWidget {
  const LayoutScreen({super.key});

  @override
  State<LayoutScreen> createState() => _LayoutScreenState();
}

class _LayoutScreenState extends State<LayoutScreen> {
  late bool _isEmailVerified;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    // Load the signed-in user's profile when the authenticated shell mounts.
    // This covers logging in within the session (main() only fetches once at
    // cold start, before the user has signed in).
    SocialCubit.get(context).getUserData();

    _isEmailVerified = FirebaseAuth.instance.currentUser?.emailVerified ?? false;

    // Start checking for email verification
    if (!_isEmailVerified) {
      _startVerificationCheck();
    }
  }

  void _startVerificationCheck() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      await FirebaseAuth.instance.currentUser?.reload();
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser?.emailVerified == true) {
        if (mounted) {
          setState(() {
            _isEmailVerified = true;
          });
          timer.cancel();
          showSnakBar(
            context: context,
            msg: "Email verified successfully!",
            color: Colors.green,
          );
          SocialCubit.get(context).emailVerified();
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return BlocConsumer<SocialCubit, States>(
      listener: (context, state) {
        if(state is NewPostState){
          navigateTo(context, NewPostScreen());
        }

      },
      builder: (context, state) {
        SocialCubit cubit = SocialCubit.get(context);
        return Scaffold(
          bottomNavigationBar: BottomNavigationBar(
            onTap: (index){
              cubit.changeBottomNavigation(index);
            },
            currentIndex: cubit.currentIndex,

              items: [
                BottomNavigationBarItem(icon: const Icon(Icons.home),label: cubit.titles[0]),
                BottomNavigationBarItem(icon: const Icon(Icons.wechat_sharp),label: cubit.titles[1]),
                BottomNavigationBarItem(icon: const Icon(Icons.post_add),label: cubit.titles[2]),
                BottomNavigationBarItem(icon: const Icon(Icons.person),label: cubit.titles[3]),
                BottomNavigationBarItem(icon: const Icon(Icons.settings),label: cubit.titles[4]),


          ]),
          appBar: AppBar(
            toolbarHeight: 40,
            actions: [
              IconButton(onPressed: (){}, icon: const Icon(Icons.notifications)),

              IconButton(onPressed: (){
                cubit.changeThemeMode();
              },
                  icon: cubit.isDarkMode?
                  const Icon(Icons.light_mode_rounded):
                  const Icon(Icons.dark_mode)),
              IconButton(
                onPressed: () async{

                  await CacheHelper.clearData().then((value){
                    navigateToAndReplace(context, LoginScreen());
                  });

                },
                icon: const Icon(Icons.logout),
              ),

            ],
            title: Text(cubit.titles[cubit.currentIndex]),
          ),
          body: _isEmailVerified?
          cubit.screens[cubit.currentIndex] :Container(
        color: Colors.amber.withValues(alpha: 0.6),
        height: 45,
        child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: Row(
        children: [
        const Icon(Icons.warning_amber),
        const SizedBox(width: 15),
        const Text("Please verify your email"),
        const Spacer(),
        defaultTextButton(
        onPressed: () {
        FirebaseAuth.instance.currentUser
            ?.sendEmailVerification()
            .then((value) {
        showSnakBar(
        context: context,
        msg: "Check your mail",
        color: Colors.amber,
        );
        }).catchError((error) {
        AppLogger.error('sendEmailVerification failed', error: error);
        });
        },
        text: "SEND",
        ),
        const SizedBox(width: 10),
        IconButton(
        onPressed: () async {
        await FirebaseAuth.instance.currentUser?.reload();
        final currentUser = FirebaseAuth.instance.currentUser;

        if (mounted) {
        setState(() {
        _isEmailVerified = currentUser?.emailVerified ?? false;
        });

        if (_isEmailVerified) {
        showSnakBar(
        context: context,
        msg: "Email verified!",
        color: Colors.green,
        );
        }
        }
        },
        icon: const Icon(Icons.refresh),
        iconSize: 20,
        ),
        ],
        ),
        ),
        ),
        );
      },
    );
  }
}