// lib/models/hive_category.dart
import 'package:flutter/material.dart';

class HiveCategory {
  final String id;
  final String name;
  final int iconCodePoint;
  final int colorArgb;

  HiveCategory({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    required this.colorArgb,
  });

  IconData get iconData => IconData(iconCodePoint, fontFamily: 'MaterialIcons');
  Color get colorValue => Color(colorArgb);
}

// Default categories
final defaultCategories = [
  HiveCategory(id: 'cat_1', name: 'ทั่วไป',    iconCodePoint: Icons.note.codePoint,        colorArgb: Colors.blueGrey.value),
  HiveCategory(id: 'cat_2', name: 'งาน',       iconCodePoint: Icons.work.codePoint,        colorArgb: Colors.indigo.value),
  HiveCategory(id: 'cat_3', name: 'ส่วนตัว',   iconCodePoint: Icons.person.codePoint,      colorArgb: Colors.teal.value),
  HiveCategory(id: 'cat_4', name: 'ไอเดีย',    iconCodePoint: Icons.lightbulb.codePoint,   colorArgb: Colors.amber.value),
  HiveCategory(id: 'cat_5', name: 'การเรียน',  iconCodePoint: Icons.school.codePoint,      colorArgb: Colors.purple.value),
];
