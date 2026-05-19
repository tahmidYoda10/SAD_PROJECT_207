import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:math' as math;
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../utils/text_styles.dart';

class KabootorAnimation extends StatefulWidget {
  final VoidCallback? onComplete;

  const KabootorAnimation({
    super.key,
    this.onComplete,
  });

  @override
  State<KabootorAnimation> createState() => _KabootorAnimationState();
}

class _KabootorAnimationState extends State<KabootorAnimation>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<Offset>> _positionAnimations;
  late List<Animation<double>> _rotationAnimations;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _messageController;
  late Animation<double> _messageAnimation;

  @override
  void initState() {
    super.initState();

    // 5 bird controllers
    _controllers = List.generate(
      5,
          (index) => AnimationController(
        duration: Duration(
          milliseconds:
          AppConstants.kabootorAnimationDuration + (index * 200),
        ),
        vsync: this,
      ),
    );

    // Position animations - birds fly upward and sideways
    _positionAnimations = List.generate(5, (index) {
      final random = math.Random(index * 7);
      final startX = -0.2 + (random.nextDouble() * 0.4);
      final endX = -1.5 + (random.nextDouble() * 3.0);
      final endY = -3.0 - (random.nextDouble() * 1.5);

      return Tween<Offset>(
        begin: Offset(startX, 0.5),
        end: Offset(endX, endY),
      ).animate(
        CurvedAnimation(
          parent: _controllers[index],
          curve: Curves.easeOut,
        ),
      );
    });

    // Rotation animations
    _rotationAnimations = List.generate(5, (index) {
      return Tween<double>(begin: 0.0, end: -0.5).animate(
        CurvedAnimation(
          parent: _controllers[index],
          curve: Curves.easeInOut,
        ),
      );
    });

    // Overlay fade
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    // Message popup
    _messageController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _messageAnimation = CurvedAnimation(
      parent: _messageController,
      curve: Curves.elasticOut,
    );

    _startAnimations();
  }

  void _startAnimations() async {
    // Fade in overlay
    _fadeController.forward();

    // Start birds with stagger
    for (int i = 0; i < _controllers.length; i++) {
      await Future.delayed(Duration(milliseconds: i * 120));
      if (mounted) {
        _controllers[i].forward();
      }
    }

    // Show message card
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      _messageController.forward();
    }

    // Complete
    await Future.delayed(
      Duration(milliseconds: AppConstants.kabootorAnimationDuration + 300),
    );
    if (mounted) {
      widget.onComplete?.call();
    }
  }

  @override
  void dispose() {
    for (var c in _controllers) {
      c.dispose();
    }
    _fadeController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        color: AppColors.black.withOpacity(0.55),
        child: Stack(
          children: [
            // Flying birds using icons
            ...List.generate(5, (index) {
              return SlideTransition(
                position: _positionAnimations[index],
                child: Center(
                  child: AnimatedBuilder(
                    animation: _rotationAnimations[index],
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _rotationAnimations[index].value,
                        child: child,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(AppConstants.paddingM),
                      decoration: BoxDecoration(
                        color: AppColors.primaryWhite.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.air_rounded,
                        size: 32.0 + (index * 6),
                        color: AppColors.primaryWhite,
                      ),
                    ),
                  ),
                ),
              );
            }),

            // Success message card
            Center(
              child: ScaleTransition(
                scale: _messageAnimation,
                child: Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: AppConstants.padding2XL,
                  ),
                  padding: const EdgeInsets.all(AppConstants.padding2XL),
                  decoration: BoxDecoration(
                    color: AppColors.primaryWhite,
                    borderRadius:
                    BorderRadius.circular(AppConstants.radiusXL),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryLime.withOpacity(0.3),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Bird icon
                      Container(
                        padding: const EdgeInsets.all(AppConstants.paddingL),
                        decoration: BoxDecoration(
                          color: AppColors.moodCalm,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.air_rounded,
                          size: 48,
                          color: AppColors.primaryLime,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spaceL),

                      Text(
                        'শান্তি পেলাম!',
                        style: AppTextStyles.h3.copyWith(
                          color: AppColors.primaryLime,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spaceS),

                      Text(
                        'আপনার কথা শেয়ার হয়েছে',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.grey600,
                        ),
                      ),

                      const SizedBox(height: AppConstants.spaceL),

                      // Decorative dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          3,
                              (i) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primaryLime
                                  .withOpacity(0.3 + (i * 0.2)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}