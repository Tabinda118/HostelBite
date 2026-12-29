import 'package:flutter/material.dart';
import 'package:hostel_bite/utils/app_colors.dart';

class CustomTextField extends StatefulWidget{
  final String label;
  final String hint;
  final IconData prefixIcon ;
  final bool isPassword;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final String? errorText;

  const CustomTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.isPassword=false,
    this.controller,
    this.keyboardType=TextInputType.text,
    this.errorText,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: widget.isPassword && !isPasswordVisible,
      keyboardType: widget.keyboardType,
      decoration: InputDecoration(
        labelText: widget.label,
        labelStyle: const TextStyle(
          color: AppColors.brown,
        ),
        floatingLabelStyle: const TextStyle(
          color: AppColors.brown,
        ),
        hintText: widget.hint,
        errorText: widget.errorText,
        errorStyle: const TextStyle(
          color: AppColors.orange,
          fontSize: 12,
        ),

        //Left side icons
        prefixIcon: Icon(
          widget.prefixIcon,
          color: AppColors.orange,
        ),

        //Right side eye icon for password
        suffixIcon: widget.isPassword ?
            IconButton(
                onPressed: (){
                  setState(() {
                    isPasswordVisible = !isPasswordVisible;
                  });
                }, icon: Icon(
              isPasswordVisible ? Icons.visibility :
                  Icons.visibility_off,
              color: AppColors.orange,
            ),): null,
        filled: true,
        fillColor: AppColors.white,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.orange,
            width: 1.5,
          ),
        ),
      ),
    );

  }
}