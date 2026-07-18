import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme{
  const AppTheme._();

  static ThemeData  lightTheme()=>ThemeData(
    primarySwatch: Colors.green,
      colorScheme: const ColorScheme.light().copyWith(primary: Colors.green),
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: const AppBarTheme(

        titleSpacing: 15,

        titleTextStyle: TextStyle(

            color: Colors.black,
            fontSize: 17,
            fontWeight: FontWeight.bold

        ),
        systemOverlayStyle: SystemUiOverlayStyle(

            statusBarColor: Colors.white,
            statusBarIconBrightness: Brightness.dark
        ),
        foregroundColor: Colors.black,

        backgroundColor: Colors.white,


      ),
      iconButtonTheme: const IconButtonThemeData(
          style: ButtonStyle(
            foregroundColor: WidgetStatePropertyAll(
                Colors.black
            ),

          )
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          type: BottomNavigationBarType.fixed,

          selectedItemColor: Colors.black
      ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(

      backgroundColor: Colors.green
    ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(
          fontWeight: FontWeight.w400,
          fontSize:20,
        ),
          bodyMedium:TextStyle(
            fontWeight: FontWeight.w400,
            fontSize:15,
          ),
          bodySmall: TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 10
          ),
        labelLarge: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 17
        ),
        labelMedium: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 13
        ),
        labelSmall: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 8
        ),


      ),
    buttonTheme: const ButtonThemeData(
    ),





  );
  static ThemeData darkTheme()=>ThemeData(
    primaryColor: Colors.red,
    colorScheme: const ColorScheme.dark().copyWith(primary: Colors.red),
    scaffoldBackgroundColor: Colors.black,
      appBarTheme: const AppBarTheme(
        titleSpacing: 20,
        titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.black,
            statusBarIconBrightness: Brightness.light
        ),
        foregroundColor: Colors.white,

        backgroundColor: Colors.black,


      ),
      iconButtonTheme: const IconButtonThemeData(
          style: ButtonStyle(

            foregroundColor: WidgetStatePropertyAll(
                Colors.white
            ),

          )
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.black,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.white
      ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Colors.white
    ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(
          fontWeight: FontWeight.w400,
          fontSize:20,
        ),
        bodyMedium:TextStyle(
          fontWeight: FontWeight.w400,
          fontSize:15,
        ),
        bodySmall: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 10
        ),
        labelLarge: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 17
        ),
        labelMedium: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 13
        ),
        labelSmall: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 8
        ),


      ),




  );


}