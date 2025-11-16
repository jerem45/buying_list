import 'package:flutter/widgets.dart';
import 'package:flutter/material.dart';

enum Categories {
  vegetables,
  fruit,
  meat,
  dairy,
  carbs,
  sweets,
  spices,
  convenience,
  hygiene,
  other,
}

class Category {
  final String text;
  final Color ctgColor;

  const Category(this.text, this.ctgColor);
}
