import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/widgets/dco_text_field.dart';

/// Adds auth-specific input settings to the shared Material 3 field.
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.errorText,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.maxLength,
    this.inputFormatters,
    this.enabled = true,
    this.icon,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? errorText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final bool enabled;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => DcoTextField(
    label: label,
    controller: controller,
    hint: hint,
    errorText: errorText,
    obscureText: obscureText,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    autofillHints: autofillHints,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    maxLength: maxLength,
    inputFormatters: inputFormatters,
    enabled: enabled,
    leadingIcon: icon,
    showCounter: false,
  );
}
