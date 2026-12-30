
import 'package:flutter/material.dart';
import 'package:aayuemployeetracking/utils/app_theme.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final String labelText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final bool obsecureText;

  const CustomTextField({
    super.key,
    required this.hintText,
    required this.labelText,
     this.prefixIcon,
    this.controller,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.obsecureText=false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obsecureText,
      decoration: InputDecoration(
        hintText: hintText,
        labelText: labelText,
        prefixIcon: Icon(prefixIcon),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: c.surfaceAlt,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: c.border,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: c.primaryStrong,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
