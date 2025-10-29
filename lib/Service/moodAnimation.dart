import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

Widget moodAnimation(String mood){
  switch (mood.toLowerCase()){
    case 'good':
      return Lottie.asset('assets/animations/happy.json',width: 150);


    case 'neutral':
      return Lottie.asset('assets/animations/net.json',width: 150);

    case 'bad':
      return Lottie.asset('assets/animations/sad.json',width: 150);
    default:
      return Container();
  }
}