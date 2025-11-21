import 'package:flutter/material.dart';

extension TextStyleNumExtension on num {
  TextStyle get thin => TextStyle(fontSize: toDouble(), fontWeight: FontWeight.w100);
  TextStyle get light => TextStyle(fontSize: toDouble(), fontWeight: FontWeight.w300);
  TextStyle get regular => TextStyle(fontSize: toDouble(), fontWeight: FontWeight.w400);
  TextStyle get medium => TextStyle(fontSize: toDouble(), fontWeight: FontWeight.w500);
  TextStyle get bold => TextStyle(fontSize: toDouble(), fontWeight: FontWeight.bold);
  TextStyle get black => TextStyle(fontSize: toDouble(), fontWeight: FontWeight.w900);
}
