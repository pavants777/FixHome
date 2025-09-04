import 'package:flutter/material.dart';
import 'package:fixhomebusiness/Constant/sizeConfig.dart';

class AppTextStyles {
  static TextStyle heading = TextStyle(
    fontSize: SizeConfig.textMultiplier * 2.2, 
    fontWeight: FontWeight.bold,
    color: Colors.black87,
  );

  static TextStyle subheading = TextStyle(
    fontSize: SizeConfig.textMultiplier * 1.6, 
    fontWeight: FontWeight.w500,
    color: Colors.black54,
  );

  static TextStyle body = TextStyle(
    fontSize: SizeConfig.textMultiplier * 1.4, 
    fontWeight: FontWeight.normal,
    color: Colors.black87,
  );

  static TextStyle label = TextStyle(
    fontSize: SizeConfig.textMultiplier * 1.2, 
    fontWeight: FontWeight.w400,
    color: Colors.black54,
  );

  static TextStyle button = TextStyle(
    fontSize: SizeConfig.textMultiplier * 1.6, 
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: 0.5,
  );
}
