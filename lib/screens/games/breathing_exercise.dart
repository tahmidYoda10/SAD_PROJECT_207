import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

class BreathingExercise extends StatefulWidget {
  const BreathingExercise({super.key});

  @override
  State<BreathingExercise> createState() => _BreathingExerciseState();
}

class _BreathingExerciseState extends State<BreathingExercise>
    with TickerProviderStateMixin {
  AnimationController? _circleController;
  Animation<double>? _circleAnimation;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  int _currentRound = 0;
  final int _totalRounds = AppConstants.breathingRounds;
  String _breathingPhase = 'Get Ready';
  bool _exerciseComplete = false;
  bool _isRunning = false;
  Color _currentColor = AppColors.primaryLime;

  final List<_BreathingPhase> _phases = [
    _BreathingPhase(
      label: 'Inhale',
      duration: AppConstants.breathingInhaleDuration,
      color: AppColors.primaryLime,
      begin: 0.6,
      end: 1.4,
    ),
    _BreathingPhase(
      label: 'Hold',
      duration: AppConstants.breathingHoldDuration,
      color: AppColors.limeLight,
      begin: 1.4,
      end: 1.4,
    ),
    _BreathingPhase(
      label: 'Exhale',
      duration: AppConstants.breathingExhaleDuration,
      color: AppColors.limeDark,
      begin: 1.4,
      end: 0.6,
    ),
  ];

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    _initCircleController(_phases[0]);
    _fadeController.forward();
    _startBreathingExercise();
  }

  void _initCircleController(_BreathingPhase phase) {
    _circleController?.dispose();
    _circleController = AnimationController(
      duration: Duration(seconds: phase.duration),
      vsync: this,
    );
    _circleAnimation = Tween<double>(
      begin: phase.begin,
      end: phase.end,
    ).animate(
      CurvedAnimation(
        parent: _circleController!,
        curve: Curves.easeInOut,
      ),
    );
  }

  void _startBreathingExercise() async {
    if (_isRunning) return;
    _isRunning = true;

    await Future.delayed(const Duration(milliseconds: 800));

    for (int round = 0; round < _totalRounds; round++) {
      if (!mounted || !_isRunning) return;

      for (var phase in _phases) {
        if (!mounted || !_isRunning) return;

        setState(() {
          _currentRound = round + 1;
          _breathingPhase = phase.label;
          _currentColor = phase.color;
        });

        _initCircleController(phase);
        _circleController!.forward();

        await Future.delayed(Duration(seconds: phase.duration));
      }
    }

    if (mounted) {
      setState(() => _exerciseComplete = true);
    }
  }

  @override
  void dispose() {
    _isRunning = false;
    _circleController?.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryWhite,
      appBar: AppBar(
        backgroundColor: AppColors.primaryWhite,
        elevation: 0,
        toolbarHeight: 70,
        leading: Container(
          margin: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.grey50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.grey200, width: 1),
              ),
              child: const Icon(Iconsax.arrow_left, size: 20),
            ),
            color: AppColors.black,
            onPressed: () {
              _isRunning = false;
              Navigator.pop(context);
            },
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Breathing Exercise',
              style: AppTextStyles.h5.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              'Find your rhythm',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.grey500,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.grey100,
                  AppColors.grey200.withOpacity(0.5),
                  AppColors.grey100,
                ],
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: _exerciseComplete ? _buildCompletionScreen() : _buildBreathingScreen(),
      ),
    );
  }

  Widget _buildBreathingScreen() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.moodCalm,
            _currentColor.withOpacity(0.08),
          ],
        ),
      ),
      child: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Round indicator
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _currentColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: _currentColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  'Round $_currentRound / $_totalRounds',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.grey700,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 60),

              // Breathing circle
              AnimatedBuilder(
                animation: _circleAnimation ?? const AlwaysStoppedAnimation(1.0),
                builder: (context, child) {
                  return Transform.scale(
                    scale: _circleAnimation?.value ?? 1.0,
                    child: child,
                  );
                },
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        _currentColor.withOpacity(0.4),
                        _currentColor.withOpacity(0.15),
                      ],
                    ),
                    border: Border.all(
                      color: _currentColor,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _currentColor.withOpacity(0.4),
                        blurRadius: 40,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      Iconsax.wind,
                      size: 72,
                      color: _currentColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 60),

              // Phase label
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Text(
                  _breathingPhase,
                  key: ValueKey(_breathingPhase),
                  style: AppTextStyles.h2.copyWith(
                    color: AppColors.grey800,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'Follow the circle and breathe naturally',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.grey500,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 60),

              // Phase indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _phases.map((phase) {
                  final isActive = phase.label == _breathingPhase;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    width: isActive ? 28 : 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: isActive ? _currentColor : AppColors.grey300,
                      borderRadius: BorderRadius.circular(100),
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: _currentColor.withOpacity(0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : [],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompletionScreen() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.moodCalm, AppColors.primaryWhite],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryLime.withOpacity(0.2),
                      AppColors.primaryLime.withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryLime.withOpacity(0.3),
                      blurRadius: 30,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Iconsax.tick_circle,
                  size: 80,
                  color: AppColors.primaryLime,
                ),
              ),
              const SizedBox(height: 32),

              Text(
                'Excellent!',
                style: AppTextStyles.h1.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),

              Text(
                'You completed the\nbreathing exercise',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.grey600,
                  height: 1.6,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryLime.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primaryLime.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Iconsax.heart,
                      size: 18,
                      color: AppColors.primaryLime,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Your mind is now calm',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primaryLime,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              CustomButton(
                label: 'Done',
                onPressed: () => Navigator.pop(context),
                width: 180,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BreathingPhase {
  final String label;
  final int duration;
  final Color color;
  final double begin;
  final double end;

  const _BreathingPhase({
    required this.label,
    required this.duration,
    required this.color,
    required this.begin,
    required this.end,
  });
}