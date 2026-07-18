import 'package:flutter/material.dart';

bool isRTL(String text) {
  if (text.isEmpty) return false;

  final arabicRegex = RegExp(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]');
  final hebrewRegex = RegExp(r'[\u0590-\u05FF]');
  final rtlRegex = RegExp(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF\u0590-\u05FF]');

  return rtlRegex.hasMatch(text);
}

TextDirection getTextDirection(String text) {
  return isRTL(text) ? TextDirection.rtl : TextDirection.ltr;
}

CrossAxisAlignment getCrossAxisAlignment(String text) {
  return isRTL(text) ? CrossAxisAlignment.end : CrossAxisAlignment.start;
}