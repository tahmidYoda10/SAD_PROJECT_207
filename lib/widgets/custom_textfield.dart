import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../utils/constants.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hintText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onFieldSubmitted;
  final VoidCallback? onSuffixIconPressed;
  final int? maxLines;
  final int? maxLength;
  final bool enabled;
  final bool readOnly;
  final String? counterText;
  final List<TextInputFormatter>? inputFormatters;

  const CustomTextField({
    super.key,
    required this.controller,
    this.focusNode,
    required this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onSuffixIconPressed,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.readOnly = false,
    this.counterText,
    this.inputFormatters,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode?.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    widget.focusNode?.removeListener(_onFocusChange);
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = widget.focusNode?.hasFocus ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      maxLines: widget.maxLines,
      maxLength: widget.maxLength,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      inputFormatters: widget.inputFormatters,
      style: AppTextStyles.inputText,
      cursorColor: AppColors.primaryLime,
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: AppTextStyles.inputHint,

        // Prefix Icon
        prefixIcon: widget.prefixIcon != null
            ? Icon(
          widget.prefixIcon,
          color: _isFocused
              ? AppColors.primaryLime
              : AppColors.grey500,
          size: AppConstants.iconM,
        )
            : null,

        // Suffix Icon
        suffixIcon: widget.suffixIcon != null
            ? IconButton(
          icon: Icon(
            widget.suffixIcon,
            color: _isFocused
                ? AppColors.primaryLime
                : AppColors.grey500,
            size: AppConstants.iconM,
          ),
          onPressed: widget.onSuffixIconPressed,
        )
            : null,

        // Counter
        counterText: widget.counterText ?? '',
        counterStyle: AppTextStyles.caption,

        // Filled
        filled: true,
        fillColor: AppColors.grey50,

        // Content Padding
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppConstants.paddingL,
          vertical: widget.maxLines! > 1
              ? AppConstants.paddingL
              : AppConstants.paddingM,
        ),

        // Border - Default
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          borderSide: const BorderSide(
            color: AppColors.grey200,
            width: 1.5,
          ),
        ),

        // Border - Enabled
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          borderSide: const BorderSide(
            color: AppColors.grey200,
            width: 1.5,
          ),
        ),

        // Border - Focused
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          borderSide: const BorderSide(
            color: AppColors.primaryLime,
            width: 2,
          ),
        ),

        // Border - Error
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 1.5,
          ),
        ),

        // Border - Focused Error
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 2,
          ),
        ),

        // Border - Disabled
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          borderSide: const BorderSide(
            color: AppColors.grey200,
            width: 1.5,
          ),
        ),

        // Error Style
        errorStyle: AppTextStyles.inputError,
        errorMaxLines: 2,
      ),
    );
  }
}