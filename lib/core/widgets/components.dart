import 'package:flutter/material.dart';

//data saved to use at any time

Widget defaultButton({
  double width = double.infinity,
  double height =50,
  Color backgroundColor = Colors.black,
  bool isBorderRadius = false,
  Color textColor = Colors.white,
  required VoidCallback function,
  required String text,
}) => Container(
  width: width,
  height: height,
  decoration: BoxDecoration(
    color: backgroundColor,
    borderRadius:
    isBorderRadius? BorderRadius.circular(10)
        :BorderRadius.circular(0),
  ),
  child: MaterialButton(
    onPressed: function,
    child: Text(
      text,
      style:  TextStyle(color:textColor),
    ),
  ),
);
Widget defaultTextButton({
  required onPressed,
  required String text

})=>TextButton(
onPressed: onPressed,
child: Text(text,style: const TextStyle(fontSize: 14),));

Widget defaultFormField({
  TextEditingController? controller,
   TextInputType? type,
  onSubmit,
  onChange,
  validate,
  String? label,
   IconData? prefix,
  IconData? suffix,
  bool isPasswordHidden=false,
  suffixPressed,
  onTap,
  hintText,
  bool isClickable = true,
  border,
  bool isPrefix =false,
  textColor,
  double? textSize,
  int? maxLines,
  bool isPassword = false,
}) => TextFormField(

  style: TextStyle(
    color: textColor,
        fontSize: textSize
  ),
  minLines: 1,
  maxLines: isPassword?1:maxLines??20,
  controller: controller,
  keyboardType: type,
  onFieldSubmitted: onSubmit,
  onChanged: onChange,
  validator: validate,
  obscureText: isPasswordHidden,
  onTap: onTap,
  enabled: isClickable,
  decoration: InputDecoration(
    hintText: hintText,
    hintStyle: const TextStyle(color: Colors.grey),
    labelText: label,
    prefixIcon: isPrefix?Icon(prefix):null,
    suffixIcon: suffix != null
        ? IconButton(onPressed: suffixPressed, icon: Icon(suffix))
        : null,
    border:  border,



  ),
);

void navigateTo(context, widget) => Navigator.
push(context, MaterialPageRoute(builder: (context) => widget));

void navigateToAndReplace(context,widget)=>Navigator.
pushReplacement(context, MaterialPageRoute(builder: (context) => widget));

void showSnakBar({context,required msg,required color}) => ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Center(child: Text(msg)),
    backgroundColor: color,
    duration: const Duration(seconds: 1),
      behavior: SnackBarBehavior.floating
  ),
);
 defaultAppBar( {
   context,
  String? tittle,
  actions,
   double height =40
})=>
    AppBar(

      toolbarHeight: height,
      leading: IconButton(
          onPressed: (){
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_ios_new_outlined)),
      title: Text(tittle??""),
      actions: actions,

);

