import 'package:flutter/material.dart';

/// Matches Arabic and Hebrew character ranges to detect right-to-left text.
final _rtlRegex = RegExp(
  r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF\u0590-\u05FF]',
);

bool isRTL(String text) {
  if (text.isEmpty) return false;
  return _rtlRegex.hasMatch(text);
}

TextDirection getTextDirection(String text) {
  return isRTL(text) ? TextDirection.rtl : TextDirection.ltr;
}

CrossAxisAlignment getCrossAxisAlignment(String text) {
  return isRTL(text) ? CrossAxisAlignment.end : CrossAxisAlignment.start;
}