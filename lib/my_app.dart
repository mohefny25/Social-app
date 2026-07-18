import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/core/theme/app_theme.dart';
import 'package:social_app/features/home/presentation/cubit/social_cubit.dart';
import 'package:social_app/features/home/presentation/cubit/social_states.dart';

class MyApp extends StatelessWidget {
   const MyApp({super.key});
  static late final Widget widget;

  @override
  Widget build(BuildContext context) {

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context)=>SocialCubit()..getUserData()..emailVerified()..getPosts())
      ],
      child: BlocConsumer<SocialCubit, States>(
  listener: (context, state) {
    // TODO: implement listener
  },
  builder: (context, state) {
    return MaterialApp(
        theme: AppTheme.lightTheme(),
        darkTheme: AppTheme.darkTheme(),
        themeMode: SocialCubit.get(context).isDarkMode?
        ThemeMode.dark:
        ThemeMode.light,
      
        debugShowCheckedModeBanner: false,
        home: widget,
      );
  },
),
    );
  }
}
