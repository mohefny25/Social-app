import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:social_app/layout/layout_screen.dart';
import 'package:social_app/modules/login/login_screen.dart';
import 'package:social_app/shared/cache_helper.dart';
import 'package:social_app/shared/components.dart';
import 'package:social_app/shared/constants.dart';
import 'firebase_options.dart';
import 'my_app.dart';

Future<void> firebaseMessagingBackgroundHandler(RemoteMessage msg)async{
  if (kDebugMode) {
    print("background message");
    print(msg.data.toString());
  }
  showSnakBar(msg: "background message", color: Colors.yellow);
}

void main( context)async{

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  var token = await FirebaseMessaging.instance.getToken();
  if (kDebugMode) {
    print("the token is $token");
  }
  FirebaseMessaging.onMessage.listen((msg){
    if (kDebugMode) {
      print("on message");
      print(msg.data.toString());
    }
    showSnakBar(msg: "on message", color: Colors.green);
  });
  FirebaseMessaging.onMessageOpenedApp.listen((msg){
    if(kDebugMode){
      print("App opened ${msg.data.toString()}");
      showSnakBar(msg: "on message opened App", color: Colors.red);
    }
  });
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);


  await FirebaseAuth.instance.setLanguageCode("en");
  await CacheHelper.init();
  uId = CacheHelper.getData(key: "uId");
  if(uId != null && uId!.isNotEmpty){
    MyApp.widget=LayoutScreen();
  }else{
    MyApp.widget=LoginScreen();
  }

  runApp(MyApp());

}



