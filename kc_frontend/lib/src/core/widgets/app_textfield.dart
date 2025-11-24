import 'package:flutter/material.dart';

class AppTextField extends StatefulWidget {
  final String hintText;
  final bool isPassword;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Color fillColor;
  final Color textColor;
  final Color hintColor;
  final double textSize;
  final double hintSize;
  final double borderRadius;

  const AppTextField({
    super.key,
    required this.hintText,
    this.isPassword = false,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.prefixIcon,
    this.suffixIcon,
    this.fillColor = Colors.white,
    this.textColor = Colors.black,
    this.hintColor = Colors.grey,
    this.textSize = 16,
    this.hintSize = 14,
    this.borderRadius = 12,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool hidePassword = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.fillColor,
        borderRadius: BorderRadius.circular(widget.borderRadius),
      ),
      child: TextField(
        controller: widget.controller,
        obscureText: widget.isPassword ? hidePassword : false,
        keyboardType: widget.keyboardType,
        style: TextStyle(
          fontSize: widget.textSize,
          color: widget.textColor,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          hintText: widget.hintText,
          hintStyle: TextStyle(
            fontSize: widget.hintSize,
            color: widget.hintColor,
          ),
          border: InputBorder.none,
          prefixIcon: widget.prefixIcon != null
              ? Padding(
                  padding: const EdgeInsets.only(left: 8, right: 4),
                  child: widget.prefixIcon,
                )
              : null,
          suffixIcon: widget.isPassword
              ? IconButton(
                  icon: Icon(
                    hidePassword ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      hidePassword = !hidePassword;
                    });
                  },
                )
              : widget.suffixIcon,
        ),
      ),
    );
  }
}
