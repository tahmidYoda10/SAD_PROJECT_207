import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import 'login_screen.dart';
import '../home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _navigateAfterSplash();
  }

  void _initializeAnimations() {
    // 1500ms duration for a smooth, high-end organic transition
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController, 
        curve: const Interval(0.0, 0.8, curve: Curves.easeInOut),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2), // Subtle luxury slide up instead of a harsh jump
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController, 
        curve: Curves.easeOutCubic,
      ),
    );

    // Creates an elegant premium pulsing effect for the loader/logo
    _pulseAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    // Forward the entrance animation, then let it repeat gracefully for the loading feel
    _animationController.forward().then((_) {
      if (mounted) {
        _animationController.repeat(reverse: true);
      }
    });
  }

  void _navigateAfterSplash() {
    // Balanced delay for premium branding setup
    Future.delayed(
      const Duration(milliseconds: 3000),
      () {
        if (mounted) {
          final authProvider = context.read<AuthProvider>();

          if (authProvider.isAuthenticated) {
            Navigator.of(context).pushReplacementNamed('/home');
          } else {
            Navigator.of(context).pushReplacementNamed('/login');
          }
        }
      },
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Perfectly matches Login/Signup slate off-white background
      body: Stack(
        children: [
          // Ultra-clean clean minimal background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFFF8FAFC),
                  const Color(0xFFF1F5F9),
                  AppColors.primaryLime.withOpacity(0.03),
                ],
              ),
            ),
          ),

          // Main Premium Branding Content
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Styled Premium Container for Logo/Emoji
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0F172A).withOpacity(0.03),
                            blurRadius: 30,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: const Text(
                        '🕊️',
                        style: TextStyle(fontSize: 64), // Slightly scaled down for premium minimalist proportion
                      ),
                    ),
                    const SizedBox(height: AppConstants.space3XL),

                    // App Title with High-end Typography Design
                    Text(
                      AppConstants.appNameBangla,
                      style: AppTextStyles.h1.copyWith(
                        color: const Color(0xFF1E293B), // Midnight deep slate text
                        fontWeight: FontWeight.w900,
                        fontSize: 42,
                        letterSpacing: -1.0, // Tight luxury letter-spacing
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceM),

                    // Elegant Clean Tagline
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingXL),
                      child: Text(
                        AppConstants.appTagline,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: const Color(0xFF64748B),
                          letterSpacing: 0.3,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Infinite Elegant Pulse Loading Section at the bottom
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  // Smooth Looping Dot Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (index) => AnimatedBuilder(
                        animation: _animationController,
                        builder: (context, child) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5.0,
                            ),
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primaryLime.withOpacity(
                                  ((_animationController.value + (index * 0.3)) % 1.0)
                                      .clamp(0.2, 1.0),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceXL),

                  // Minimal Luxury Initialization Copy
                  Text(
                    'Initializing journey...',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: const Color(0xFF94A3B8),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}