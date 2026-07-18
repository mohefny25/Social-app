import 'package:flutter/cupertino.dart';

Widget conditionalBuilder({
  required BuildContext context,
  required bool condition,
  required WidgetBuilder builder,
  WidgetBuilder? fallback,
}) {
  return condition ? builder(context) : (fallback != null ? fallback(context) : const SizedBox.shrink());
}