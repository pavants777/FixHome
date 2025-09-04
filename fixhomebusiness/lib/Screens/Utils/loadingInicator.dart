import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:loading_indicator/loading_indicator.dart';

Widget LoadingIndicatorWidget() {
  return Positioned.fill(
    child: Stack(
      children: [
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(color: Colors.black.withOpacity(0)),
        ),
        const Center(
          child: SizedBox(
            width: 60,
            height: 60,
            child: LoadingIndicator(
              indicatorType: Indicator.ballRotate,
              colors: [Colors.red, Colors.blue, Colors.indigo],
              strokeWidth: 10,
            ),
          ),
        ),
      ],
    ),
  );
}
