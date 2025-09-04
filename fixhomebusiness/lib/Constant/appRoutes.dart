import 'package:flutter/material.dart';
import 'package:fixhomebusiness/Screens/splashScreen.dart';
import 'package:fixhomebusiness/Screens/Auth/loginPage.dart';
import 'package:fixhomebusiness/Screens/Auth/signUpPage.dart';
import 'package:fixhomebusiness/Services/network_wrapper.dart';
import 'package:fixhomebusiness/Screens/Utils/errorScreen.dart';
import 'package:fixhomebusiness/Screens/homePages/homePage.dart';
import 'package:fixhomebusiness/Screens/homePages/profilePage.dart';

class Routes {
  static String splash = '/';
  static String home = '/home';
  static String login = '/login';
  static String error = '/error';
  static String register = '/register';
  static String profile = '/profile';
}

class AppPages {
  static Map<String, WidgetBuilder> routes = {
    Routes.splash : (context) => SplashScreen(),
    Routes.home : (context) => NetworkHandler(child: HomePage()),
    Routes.login : (context) => NetworkHandler(child: BusinessLoginPage()),
    Routes.error : (context) => NetworkHandler(child: ErrorScreen()),
    Routes.register : (context) => NetworkHandler(child: BusinessRegisterPage()),
    Routes.profile : (context) => NetworkHandler(child: BusinessProfilePage()),
  };
}
