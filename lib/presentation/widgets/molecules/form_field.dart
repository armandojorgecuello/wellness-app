import 'package:flutter/material.dart';
import '../atoms/text_input.dart';

class FormFieldMolecule extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffix;
  
  const FormFieldMolecule({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return TextInputAtom(
      controller: controller,
      label: label,
      hint: hint,
      icon: icon,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      suffix: suffix,
    );
  }
}
