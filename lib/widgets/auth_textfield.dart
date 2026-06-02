import 'package:flutter/material.dart';

import '../utils/colors.dart';

class AuthTextField extends StatelessWidget {
  String? hintText;
  int? length;
  Color? hintColor;
  Color? txtColor;
  final TextEditingController? controller;
  AuthTextField({
    super.key,
    this.hintText,
    this.controller,
    this.length,
    this.hintColor,
    this.txtColor,
  });

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Container(
      height: 55,
      width: screenWidth,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(width: 1, color: AppColors.borderColor),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15),
        child: Center(
          child: TextField(
            maxLength: length,
            style: TextStyle(color: txtColor ?? null),

            controller: controller,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: hintText,
              hintStyle: TextStyle(
                fontWeight: FontWeight.w300,
                color: hintColor ?? null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
