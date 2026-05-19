import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:iconsax/iconsax.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  late TextEditingController _otpController;
  late FocusNode _otpFocusNode;
  bool _isVerifying = false;
  bool _canResend = false;
  late int _resendCountdown;

  @override
  void initState() {
    super.initState();
    _otpController = TextEditingController();
    _otpFocusNode = FocusNode();
    _resendCountdown = AppConstants.otpResendDelay;
    _startResendTimer();
  }

  void _startResendTimer() {
    Future.delayed(Duration(seconds: _resendCountdown), () {
      if (mounted) {
        setState(() => _canResend = true);
      }
    });
  }

  void _handleResendOtp() {
    if (!_canResend) return;

    setState(() {
      _canResend = false;
      _resendCountdown = AppConstants.otpResendDelay;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('নতুন OTP পাঠানো হয়েছে'),
        backgroundColor: AppColors.success,
      ),
    );

    _startResendTimer();
  }

  void _handleVerifyOtp() async {
    if (_otpController.text.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('সঠিক OTP দিন'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isVerifying = true);

    // Simulate verification delay
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() => _isVerifying = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ইমেইল যাচাই সফল!'),
          backgroundColor: AppColors.success,
        ),
      );

      Future.delayed(const Duration(milliseconds: 500), () {
        Navigator.of(context).pushReplacementNamed('/home');
      });
    }
  }

  @override
  void dispose() {
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryWhite,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left),
          color: AppColors.black,
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingXL,
              vertical: AppConstants.paddingL,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ইমেইল যাচাই করুন',
                      style: AppTextStyles.h2,
                    ),
                    const SizedBox(height: AppConstants.spaceS),
                    Text(
                      'আপনার ইমেইলে পাঠানো ৬ ডিজিটের OTP প্রবেশ করুন',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.greyMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.space3XL),

                // Illustration
                Center(
                  child: Text(
                    '✉️',
                    style: TextStyle(fontSize: 80),
                  ),
                ),
                const SizedBox(height: AppConstants.space2XL),

                // OTP Input
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OTP কোড',
                      style: AppTextStyles.inputLabel,
                    ),
                    const SizedBox(height: AppConstants.spaceL),
                    Pinput(
                      controller: _otpController,
                      focusNode: _otpFocusNode,
                      length: 6,
                      defaultPinTheme: PinTheme(
                        width: 50,
                        height: 56,
                        textStyle: AppTextStyles.h3.copyWith(
                          color: AppColors.black,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusM,
                          ),
                          border: Border.all(
                            color: AppColors.greyLight,
                            width: 2,
                          ),
                        ),
                      ),
                      focusedPinTheme: PinTheme(
                        width: 50,
                        height: 56,
                        textStyle: AppTextStyles.h3.copyWith(
                          color: AppColors.black,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusM,
                          ),
                          border: Border.all(
                            color: AppColors.primaryLime,
                            width: 2,
                          ),
                        ),
                      ),
                      submittedPinTheme: PinTheme(
                        width: 50,
                        height: 56,
                        textStyle: AppTextStyles.h3.copyWith(
                          color: AppColors.primaryWhite,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLime,
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusM,
                          ),
                        ),
                      ),
                      onCompleted: (_) => _handleVerifyOtp(),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.space3XL),

                // Verify Button
                CustomButton(
                  label: 'যাচাই করুন',
                  isLoading: _isVerifying,
                  onPressed: _handleVerifyOtp,
                ),
                const SizedBox(height: AppConstants.space2XL),

                // Resend OTP
                Center(
                  child: Column(
                    children: [
                      Text(
                        'OTP পাননি?',
                        style: AppTextStyles.bodySmall,
                      ),
                      const SizedBox(height: AppConstants.spaceM),
                      if (_canResend)
                        TextButton(
                          onPressed: _handleResendOtp,
                          child: Text(
                            'পুনরায় পাঠান',
                            style: AppTextStyles.link.copyWith(
                              decoration: TextDecoration.none,
                            ),
                          ),
                        )
                      else
                        Text(
                          'পুনরায় পাঠান: ${_resendCountdown}s এর মধ্যে',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.greyMedium,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}