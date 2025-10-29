import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'model.g.dart';

@HiveType(typeId:0)
class MoodEntry extends HiveObject{
  @HiveField(0)
  final DateTime date;

  @HiveField(1)

  final int sleepQuality;

  @HiveField(2)
  final int StressLevel;

  @HiveField(3)

  final int physicalQulity;

  @HiveField(5)

  final String PredictedMood;


  MoodEntry({
    required this.date,
    required this.sleepQuality,
    required this.StressLevel,
    required this.physicalQulity,
    required this.PredictedMood,
});

}
