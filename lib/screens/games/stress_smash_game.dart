import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:math' as math;
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import '../../utils/mood_icons.dart';
import '../../widgets/custom_button.dart';

class StressSmashGame extends StatefulWidget {
  const StressSmashGame({super.key});

  @override
  State<StressSmashGame> createState() => _StressSmashGameState();
}

class _StressSmashGameState extends State<StressSmashGame>
    with TickerProviderStateMixin {
  late AnimationController _timerController;
  int _score = 0;
  int _timeLeft = AppConstants.stressSmashDuration;
  bool _gameOver = false;
  final List<_StressBall> _balls = [];
  final math.Random _random = math.Random();
  bool _generating = false;

  @override
  void initState() {
    super.initState();
    _timerController = AnimationController(
      duration: Duration(seconds: AppConstants.stressSmashDuration),
      vsync: this,
    )..addListener(_updateTimer);
    _startGame();
  }

  void _startGame() {
    setState(() {
      _score = 0;
      _timeLeft = AppConstants.stressSmashDuration;
      _gameOver = false;
      _balls.clear();
      _generating = true;
    });
    _timerController.reset();
    _timerController.forward();
    _generateBalls();
  }

  void _updateTimer() {
    if (!mounted) return;
    setState(() {
      _timeLeft =
          (AppConstants.stressSmashDuration * (1 - _timerController.value))
              .ceil();
    });
    if (_timerController.isCompleted) _endGame();
  }

  void _generateBalls() async {
    while (_generating && mounted && !_gameOver) {
      if (_balls.length < 6) {
        setState(() {
          for (int i = 0; i < 2; i++) {
            _balls.add(_StressBall(
              id: DateTime.now().microsecondsSinceEpoch + i,
              x: _random.nextDouble() * 0.78 + 0.05,
              y: _random.nextDouble() * 0.50 + 0.25,
              moodKey: AppConstants
                  .moodKeys[_random.nextInt(AppConstants.moodKeys.length)],
            ));
          }
        });
      }
      await Future.delayed(const Duration(milliseconds: 1000));
    }
  }

  void _smashBall(int id) {
    if (_gameOver) return;
    setState(() {
      _balls.removeWhere((b) => b.id == id);
      _score += 10;
    });
  }

  void _endGame() {
    if (_gameOver) return;
    setState(() {
      _gameOver = true;
      _generating = false;
    });
    _timerController.stop();
  }

  @override
  void dispose() {
    _generating = false;
    _timerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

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
              _generating = false;
              _timerController.stop();
              Navigator.pop(context);
            },
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Stress Smash',
              style: AppTextStyles.h5.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              'Release your frustration',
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
      body: Stack(
        children: [
          // Background
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.moodAngry,
                  AppColors.error.withOpacity(0.05),
                ],
              ),
            ),
          ),

          // Stress balls
          ..._balls.map((ball) {
            return Positioned(
              left: ball.x * screenSize.width,
              top: ball.y * screenSize.height,
              child: GestureDetector(
                onTap: () => _smashBall(ball.id),
                child: _StressBallWidget(ball: ball),
              ),
            );
          }),

          // HUD
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _HudCard(
                    label: 'Score',
                    value: _score.toString(),
                    icon: Iconsax.flash,
                    color: AppColors.error,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${_timeLeft}s',
                            style: AppTextStyles.bodySmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: _timeLeft <= 10
                                  ? AppColors.error
                                  : AppColors.grey700,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(100),
                            child: LinearProgressIndicator(
                              value: _timeLeft /
                                  AppConstants.stressSmashDuration,
                              backgroundColor: AppColors.grey200,
                              color: _timeLeft <= 10
                                  ? AppColors.error
                                  : AppColors.warning,
                              minHeight: 8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _HudCard(
                    label: 'Remaining',
                    value: _balls.length.toString(),
                    icon: Iconsax.warning_2,
                    color: AppColors.warning,
                  ),
                ],
              ),
            ),
          ),

          if (_gameOver)
            Container(
              color: AppColors.black.withOpacity(0.6),
              child: Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 32),
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: AppColors.primaryWhite,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.error.withOpacity(0.2),
                        blurRadius: 30,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.15),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.error.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Iconsax.flash,
                          size: 56,
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Game Over!',
                        style: AppTextStyles.h2.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your Score',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.grey500,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _score.toString(),
                        style: AppTextStyles.display.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w900,
                          fontSize: 48,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLime.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Stress released!',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.primaryLime,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          CustomButton(
                            label: 'Play Again',
                            onPressed: _startGame,
                            width: 140,
                          ),
                          CustomButton(
                            label: 'Exit',
                            onPressed: () => Navigator.pop(context),
                            width: 140,
                            variant: ButtonVariant.outline,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Stress Ball Widget ──
class _StressBallWidget extends StatefulWidget {
  final _StressBall ball;
  const _StressBallWidget({required this.ball});

  @override
  State<_StressBallWidget> createState() => _StressBallWidgetState();
}

class _StressBallWidgetState extends State<_StressBallWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation =
        Tween<double>(begin: 1.0, end: 1.12).animate(CurvedAnimation(
            parent: _pulseController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.getMoodAccent(widget.ball.moodKey);
    return ScaleTransition(
      scale: _pulseAnimation,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [
            accent.withOpacity(0.95),
            accent.withOpacity(0.6),
          ]),
          boxShadow: [
            BoxShadow(
              color: accent.withOpacity(0.5),
              blurRadius: 16,
              spreadRadius: 4,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          MoodIcons.getIcon(widget.ball.moodKey),
          size: 38,
          color: AppColors.primaryWhite,
        ),
      ),
    );
  }
}

// ── HUD Card ──
class _HudCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _HudCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryWhite,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.grey100, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.h4.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.grey500,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _StressBall {
  final int id;
  final double x;
  final double y;
  final String moodKey;

  const _StressBall({
    required this.id,
    required this.x,
    required this.y,
    required this.moodKey,
  });
}