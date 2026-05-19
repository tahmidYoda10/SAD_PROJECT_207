import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:math' as math;
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

class BubblePopGame extends StatefulWidget {
  const BubblePopGame({super.key});

  @override
  State<BubblePopGame> createState() => _BubblePopGameState();
}

class _BubblePopGameState extends State<BubblePopGame>
    with TickerProviderStateMixin {
  late AnimationController _timerController;
  int _score = 0;
  int _timeLeft = AppConstants.bubblePopDuration;
  bool _gameOver = false;
  final List<_Bubble> _bubbles = [];
  final math.Random _random = math.Random();
  bool _generating = false;

  @override
  void initState() {
    super.initState();
    _timerController = AnimationController(
      duration: Duration(seconds: AppConstants.bubblePopDuration),
      vsync: this,
    )..addListener(_updateTimer);
    _startGame();
  }

  void _startGame() {
    setState(() {
      _score = 0;
      _timeLeft = AppConstants.bubblePopDuration;
      _gameOver = false;
      _bubbles.clear();
      _generating = true;
    });
    _timerController.reset();
    _timerController.forward();
    _generateBubbles();
  }

  void _updateTimer() {
    if (!mounted) return;
    setState(() {
      _timeLeft = (AppConstants.bubblePopDuration * (1 - _timerController.value))
          .ceil();
    });
    if (_timerController.isCompleted) _endGame();
  }

  void _generateBubbles() async {
    while (_generating && mounted && !_gameOver) {
      if (_bubbles.length < 8) {
        setState(() {
          for (int i = 0; i < 3; i++) {
            _bubbles.add(_Bubble(
              id: DateTime.now().microsecondsSinceEpoch + i,
              size: _random.nextDouble() * 25 + 35,
              x: _random.nextDouble() * 0.78 + 0.05,
              y: _random.nextDouble() * 0.55 + 0.20,
            ));
          }
        });
      }
      await Future.delayed(const Duration(milliseconds: 1200));
    }
  }

  void _popBubble(int id) {
    if (_gameOver) return;
    setState(() {
      _bubbles.removeWhere((b) => b.id == id);
      _score++;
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
              'Bubble Pop',
              style: AppTextStyles.h5.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              'Tap to pop bubbles',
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
                  AppColors.moodCalm,
                  AppColors.primaryLime.withOpacity(0.05),
                ],
              ),
            ),
          ),

          // Bubbles
          ..._bubbles.map((bubble) {
            return Positioned(
              left: bubble.x * screenSize.width,
              top: bubble.y * screenSize.height,
              child: GestureDetector(
                onTap: () => _popBubble(bubble.id),
                child: _BubbleWidget(bubble: bubble),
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
                    icon: Iconsax.star,
                    color: AppColors.primaryLime,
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
                            borderRadius:
                                BorderRadius.circular(100),
                            child: LinearProgressIndicator(
                              value: _timeLeft /
                                  AppConstants.bubblePopDuration,
                              backgroundColor: AppColors.grey200,
                              color: _timeLeft <= 10
                                  ? AppColors.error
                                  : AppColors.primaryLime,
                              minHeight: 8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _HudCard(
                    label: 'Bubbles',
                    value: _bubbles.length.toString(),
                    icon: Iconsax.bubble,
                    color: AppColors.info,
                  ),
                ],
              ),
            ),
          ),

          // Game Over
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
                        color: AppColors.primaryLime.withOpacity(0.2),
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
                          color: AppColors.primaryLime.withOpacity(0.15),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryLime.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Iconsax.star,
                          size: 56,
                          color: AppColors.primaryLime,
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
                      const SizedBox(height: 12),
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
                          color: AppColors.primaryLime,
                          fontWeight: FontWeight.w900,
                          fontSize: 48,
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

// ── Bubble Widget ──
class _BubbleWidget extends StatefulWidget {
  final _Bubble bubble;
  const _BubbleWidget({required this.bubble});

  @override
  State<_BubbleWidget> createState() => _BubbleWidgetState();
}

class _BubbleWidgetState extends State<_BubbleWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      duration:
          Duration(milliseconds: 1500 + math.Random().nextInt(1000)),
      vsync: this,
    )..repeat(reverse: true);
    _floatAnimation = Tween<double>(begin: -5, end: 5).animate(
        CurvedAnimation(parent: _floatController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = [
      AppColors.primaryLime,
      AppColors.limeLight,
      AppColors.info,
      AppColors.warning,
    ];
    final color = colors[widget.bubble.id % colors.length];
    final size = widget.bubble.size;

    return AnimatedBuilder(
      animation: _floatAnimation,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _floatAnimation.value),
        child: child,
      ),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withOpacity(0.9),
              color.withOpacity(0.5),
            ],
            center: const Alignment(-0.3, -0.3),
          ),
          border: Border.all(color: color.withOpacity(0.8), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 12,
              spreadRadius: 3,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          Iconsax.bubble,
          size: size * 0.45,
          color: AppColors.primaryWhite.withOpacity(0.8),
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

class _Bubble {
  final int id;
  final double size;
  final double x;
  final double y;

  const _Bubble({
    required this.id,
    required this.size,
    required this.x,
    required this.y,
  });
}