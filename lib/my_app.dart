import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/cubit/cubit.dart';
import 'package:social_app/shared/style/theme_manger.dart';

import 'cubit/states.dart';
class MyApp extends StatelessWidget {
   MyApp({super.key});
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
        theme: ThemeManger.lightTheme(),
        darkTheme: ThemeManger.darkTheme(),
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
