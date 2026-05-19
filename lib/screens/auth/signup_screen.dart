import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iconsax/iconsax.dart';
import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/custom_button.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;

  late FocusNode _usernameFocus;
  late FocusNode _emailFocus;
  late FocusNode _passwordFocus;
  late FocusNode _confirmPasswordFocus;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeToTerms = false;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();

    _usernameFocus = FocusNode();
    _emailFocus = FocusNode();
    _passwordFocus = FocusNode();
    _confirmPasswordFocus = FocusNode();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    _usernameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();

    super.dispose();
  }

  void _handleSignup() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      debugPrint('Form validation failed');
      return;
    }

  
    if (!_agreeToTerms) {
      _showErrorSnackBar('You must agree to the Terms and Conditions');
      return;
    }

    final authProvider = context.read<AuthProvider>();

    final success = await authProvider.signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      username: _usernameController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      _showSuccessSnackBar('Account created successfully!');

      await Future.delayed(const Duration(milliseconds: 1500));

      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    } else {
      _showErrorSnackBar(
        authProvider.errorMessage ?? 'Sign up failed',
      );
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Iconsax.close_circle, color: AppColors.primaryWhite),
            const SizedBox(width: AppConstants.spaceM),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Iconsax.tick_circle, color: AppColors.primaryWhite),
            const SizedBox(width: AppConstants.spaceM),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Matching sleek slate off-white background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left),
          color: const Color(0xFF1E293B),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              // Balanced width constraint matching the login screen web design
              constraints: const BoxConstraints(maxWidth: 440),
              margin: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingXL,
                vertical: AppConstants.paddingL,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32), // Premium deep corners
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withOpacity(0.05),
                    blurRadius: 40,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.paddingXL * 1.5),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Centered Header Section
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Create Account',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.h2.copyWith(
                              fontWeight: FontWeight.w800, // Luxury bold styling
                              letterSpacing: -0.8,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: AppConstants.spaceS),
                          Text(
                            'Join us today to begin your journey',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.greyMedium,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.space3XL),

                      // Username Field
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Username',
                            style: AppTextStyles.inputLabel.copyWith(
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF334155),
                            ),
                          ),
                          const SizedBox(height: AppConstants.spaceM),
                          CustomTextField(
                            controller: _usernameController,
                            focusNode: _usernameFocus,
                            hintText: 'Choose a username',
                            prefixIcon: Iconsax.user,
                            validator: Validators.validateUsername,
                            onFieldSubmitted: (_) {
                              _usernameFocus.unfocus();
                              _emailFocus.requestFocus();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.space2XL),

                      // Email Field
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Email Address',
                            style: AppTextStyles.inputLabel.copyWith(
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF334155),
                            ),
                          ),
                          const SizedBox(height: AppConstants.spaceM),
                          CustomTextField(
                            controller: _emailController,
                            focusNode: _emailFocus,
                            hintText: 'your@email.com',
                            prefixIcon: Iconsax.sms,
                            keyboardType: TextInputType.emailAddress,
                            validator: Validators.validateEmail,
                            onFieldSubmitted: (_) {
                              _emailFocus.unfocus();
                              _passwordFocus.requestFocus();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.space2XL),

                      // Password Field
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Password',
                            style: AppTextStyles.inputLabel.copyWith(
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF334155),
                            ),
                          ),
                          const SizedBox(height: AppConstants.spaceM),
                          CustomTextField(
                            controller: _passwordController,
                            focusNode: _passwordFocus,
                            hintText: '••••••••',
                            prefixIcon: Iconsax.lock,
                            obscureText: _obscurePassword,
                            suffixIcon: _obscurePassword
                                ? Iconsax.eye_slash
                                : Iconsax.eye,
                            onSuffixIconPressed: () {
                              setState(() => _obscurePassword = !_obscurePassword);
                            },
                            validator: Validators.validatePassword,
                            onFieldSubmitted: (_) {
                              _passwordFocus.unfocus();
                              _confirmPasswordFocus.requestFocus();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.space2XL),

                      // Confirm Password Field
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Confirm Password',
                            style: AppTextStyles.inputLabel.copyWith(
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF334155),
                            ),
                          ),
                          const SizedBox(height: AppConstants.spaceM),
                          CustomTextField(
                            controller: _confirmPasswordController,
                            focusNode: _confirmPasswordFocus,
                            hintText: '••••••••',
                            prefixIcon: Iconsax.lock,
                            obscureText: _obscureConfirmPassword,
                            suffixIcon: _obscureConfirmPassword
                                ? Iconsax.eye_slash
                                : Iconsax.eye,
                            onSuffixIconPressed: () {
                              setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                            },
                            validator: (value) => Validators.validateConfirmPassword(
                              value,
                              _passwordController.text,
                            ),
                            onFieldSubmitted: (_) => _handleSignup(),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spaceXL),

                      // Terms & Conditions Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: Checkbox(
                              value: _agreeToTerms,
                              onChanged: (value) {
                                setState(() => _agreeToTerms = value ?? false);
                              },
                              activeColor: AppColors.primaryLime,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'I agree to the Terms and Privacy Policy',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: const Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.space3XL),

                      // Signup Button
                      Consumer<AuthProvider>(
                        builder: (context, authProvider, _) {
                          return CustomButton(
                            label: 'Sign Up',
                            isLoading: authProvider.isLoading,
                            disabled: authProvider.isLoading,
                            onPressed: authProvider.isLoading ? null : _handleSignup,
                          );
                        },
                      ),
                      const SizedBox(height: AppConstants.space2XL),

                      // Login Link Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account?',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: const Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(width: 6),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pushReplacementNamed('/login');
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'Log In',
                              style: AppTextStyles.link.copyWith(
                                decoration: TextDecoration.none,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}