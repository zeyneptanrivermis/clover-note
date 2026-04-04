import 'package:flutter/material.dart';

class ActivityModel {
  final int iconCode;
  final int iconColorValue;
  final int bgColorValue;
  final String title;
  final String subtitle;
  final String time;
  final bool isLast;

  ActivityModel({
    required this.iconCode,
    required this.iconColorValue,
    required this.bgColorValue,
    required this.title,
    required this.subtitle,
    required this.time,
    this.isLast = false,
  });

  // Getters for Flutter UI types
  IconData get icon => IconData(iconCode, fontFamily: 'MaterialIcons');
  Color get iconColor => Color(iconColorValue);
  Color get bgColor => Color(bgColorValue);

  Map<String, dynamic> toMap() {
    return {
      'iconCode': iconCode,
      'iconColorValue': iconColorValue,
      'bgColorValue': bgColorValue,
      'title': title,
      'subtitle': subtitle,
      'time': time,
    };
  }

  factory ActivityModel.fromMap(Map<String, dynamic> map) {
    return ActivityModel(
      iconCode: map['iconCode'],
      iconColorValue: map['iconColorValue'],
      bgColorValue: map['bgColorValue'],
      title: map['title'],
      subtitle: map['subtitle'],
      time: map['time'],
    );
  }
}








