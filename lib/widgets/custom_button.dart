import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../utils/constants.dart';

enum ButtonSize { small, medium, large }
enum ButtonVariant { primary, secondary, outline, text }

class CustomButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool disabled;
  final IconData? icon;
  final ButtonSize size;
  final ButtonVariant variant;
  final double? width;

  const CustomButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.disabled = false,
    this.icon,
    this.size = ButtonSize.large,
    this.variant = ButtonVariant.primary,
    this.width,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (!widget.disabled && !widget.isLoading) {
      setState(() => _isPressed = true);
      _animationController.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (!widget.disabled && !widget.isLoading) {
      setState(() => _isPressed = false);
      _animationController.reverse();
    }
  }

  void _handleTapCancel() {
    if (!widget.disabled && !widget.isLoading) {
      setState(() => _isPressed = false);
      _animationController.reverse();
    }
  }

  double _getHeight() {
    switch (widget.size) {
      case ButtonSize.small:
        return AppConstants.buttonHeightS;
      case ButtonSize.medium:
        return AppConstants.buttonHeightM;
      case ButtonSize.large:
        return AppConstants.buttonHeightL;
    }
  }

  TextStyle _getTextStyle() {
    switch (widget.size) {
      case ButtonSize.small:
        return AppTextStyles.buttonSmall;
      case ButtonSize.medium:
        return AppTextStyles.buttonMedium;
      case ButtonSize.large:
        return AppTextStyles.buttonLarge;
    }
  }

  Color _getBackgroundColor() {
    if (widget.disabled || widget.isLoading) {
      return AppColors.grey300;
    }

    switch (widget.variant) {
      case ButtonVariant.primary:
        return AppColors.primaryLime;
      case ButtonVariant.secondary:
        return AppColors.limeLight;
      case ButtonVariant.outline:
        return Colors.transparent;
      case ButtonVariant.text:
        return Colors.transparent;
    }
  }

  Color _getTextColor() {
    if (widget.disabled || widget.isLoading) {  
      return AppColors.grey500;
    }

    switch (widget.variant) {
      case ButtonVariant.primary:
        return AppColors.primaryWhite;
      case ButtonVariant.secondary:
        return AppColors.black;
      case ButtonVariant.outline:
        return AppColors.primaryLime;
      case ButtonVariant.text:
        return AppColors.primaryLime;
    }
  }

  BoxBorder? _getBorder() {
    if (widget.variant == ButtonVariant.outline) {
      return Border.all(
        color: widget.disabled || widget.isLoading
            ? AppColors.grey300
            : AppColors.primaryLime,
        width: 2,
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: widget.disabled || widget.isLoading ? null : widget.onPressed,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: widget.width ?? double.infinity,
          height: _getHeight(),
          decoration: BoxDecoration(
            color: _getBackgroundColor(),
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
            border: _getBorder(),
            boxShadow: widget.variant == ButtonVariant.primary &&
                !widget.disabled &&
                !widget.isLoading
                ? [
              BoxShadow(
                color: AppColors.primaryLime.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ]
                : null,
          ),
          child: widget.isLoading
              ? Center(
            child: SpinKitThreeBounce(
              color: widget.variant == ButtonVariant.primary
                  ? AppColors.primaryWhite
                  : AppColors.primaryLime,
              size: 20,
            ),
          )
              : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  color: _getTextColor(),
                  size: AppConstants.iconS,
                ),
                const SizedBox(width: AppConstants.spaceM),
              ],
              Text(
                widget.label,
                style: _getTextStyle().copyWith(
                  color: _getTextColor(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}