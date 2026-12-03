import 'package:material_ui/material_ui.dart';

/// Labelled text field with consistent styling and validation display.
class AppTextField extends StatelessWidget {
  const new({
    required this.label,
    this.controller,
    this.hint,
    this.validator,
    this.onChanged,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.minLines,
    this.autofocus = false,
    this.obscureText = false,
    this.prefixIcon,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int? maxLines;
  final int? minLines;
  final bool autofocus;
  final bool obscureText;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    validator: validator,
    onChanged: onChanged,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    maxLines: obscureText ? 1 : maxLines,
    minLines: minLines,
    autofocus: autofocus,
    obscureText: obscureText,
    autovalidateMode: AutovalidateMode.onUserInteraction,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint: (maxLines ?? 2) > 1,
      prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
    ),
  );
}
