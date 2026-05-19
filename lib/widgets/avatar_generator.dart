import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../utils/constants.dart';
import '../services/avatar_service.dart';

class AvatarGenerator extends StatefulWidget {
  final String username;
  final double size;
  final VoidCallback? onRegeneratePressed;
  final Function(String)? onAvatarSelected;

  const AvatarGenerator({
    super.key,
    required this.username,
    this.size = AppConstants.avatarXL,
    this.onRegeneratePressed,
    this.onAvatarSelected,
  });

  @override
  State<AvatarGenerator> createState() => _AvatarGeneratorState();
}

class _AvatarGeneratorState extends State<AvatarGenerator>
    with SingleTickerProviderStateMixin {
  late String _currentAvatarUrl;
  late List<String> _avatarOptions;
  int _currentStyleIndex = 0;
  late AnimationController _rotationController;
  late Animation<double> _rotationAnimation;
  bool _isRegenerating = false;

  @override
  void initState() {
    super.initState();
    _avatarOptions = AvatarService.generateAvatarOptions(widget.username);
    _currentAvatarUrl = _avatarOptions[0];

    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _rotationAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _rotationController, curve: Curves.easeInOut),
    );
  }

  void _nextAvatar() {
    if (_isRegenerating) return;

    setState(() => _isRegenerating = true);
    _rotationController.forward(from: 0.0);

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _currentStyleIndex = (_currentStyleIndex + 1) % _avatarOptions.length;
          _currentAvatarUrl = _avatarOptions[_currentStyleIndex];
          _isRegenerating = false;
        });
        widget.onAvatarSelected?.call(_currentAvatarUrl);
      }
    });
  }

  void _regenerateRandom() {
    if (_isRegenerating) return;

    setState(() => _isRegenerating = true);
    _rotationController.forward(from: 0.0);

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        final newUsername = '${widget.username}_${DateTime.now().millisecondsSinceEpoch}';
        final newOptions = AvatarService.generateAvatarOptions(newUsername);
        
        setState(() {
          _avatarOptions = newOptions;
          _currentStyleIndex = 0;
          _currentAvatarUrl = _avatarOptions[0];
          _isRegenerating = false;
        });
        widget.onAvatarSelected?.call(_currentAvatarUrl);
      }
    });
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Avatar Display with Rotation Animation ──
        RotationTransition(
          turns: _rotationAnimation,
          child: Container(
            width: widget.size + 16,
            height: widget.size + 16,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryLime,
                  AppColors.primaryLime.withOpacity(0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryLime.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryWhite,
              ),
              child: CircleAvatar(
                radius: widget.size / 2,
                backgroundImage: NetworkImage(_currentAvatarUrl),
                backgroundColor: AppColors.grey200,
                onBackgroundImageError: (_, __) {
                  // Fallback to initials if image fails
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // ── Style Name ──
        if (_avatarOptions.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryLime.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primaryLime.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Text(
              _getStyleName(_currentStyleIndex),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primaryLime,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
        const SizedBox(height: 20),

        // ── Avatar Style Selector ──
        SizedBox(
          height: 70,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _avatarOptions.length,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemBuilder: (context, index) {
              final isSelected = index == _currentStyleIndex;
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: () {
                    if (!_isRegenerating) {
                      setState(() {
                        _rotationController.forward(from: 0.0);
                        Future.delayed(const Duration(milliseconds: 300), () {
                          if (mounted) {
                            setState(() {
                              _currentStyleIndex = index;
                              _currentAvatarUrl = _avatarOptions[index];
                            });
                            widget.onAvatarSelected?.call(_currentAvatarUrl);
                          }
                        });
                      });
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryLime
                            : AppColors.grey200,
                        width: isSelected ? 3 : 2,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primaryLime.withOpacity(0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryWhite,
                      ),
                      child: ClipOval(
                        child: Image.network(
                          _avatarOptions[index],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: AppColors.grey100,
                              child: const Icon(Iconsax.user),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),

        // ── Action Buttons ──
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Next Style Button
            Container(
              decoration: BoxDecoration(
                color: AppColors.grey50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.grey200, width: 1.5),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _isRegenerating ? null : _nextAvatar,
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Iconsax.arrow_right_3,
                          size: 18,
                          color: _isRegenerating
                              ? AppColors.grey400
                              : AppColors.grey700,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Next Style',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: FontWeight.w700,
                            color: _isRegenerating
                                ? AppColors.grey400
                                : AppColors.grey700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Regenerate Button
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isRegenerating
                      ? [AppColors.grey300, AppColors.grey300]
                      : [
                          AppColors.primaryLime,
                          AppColors.primaryLime.withOpacity(0.85),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: _isRegenerating
                    ? []
                    : [
                        BoxShadow(
                          color: AppColors.primaryLime.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _isRegenerating ? null : _regenerateRandom,
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_isRegenerating)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(
                                AppColors.primaryWhite,
                              ),
                            ),
                          )
                        else
                          const Icon(
                            Iconsax.refresh,
                            size: 18,
                            color: AppColors.primaryWhite,
                          ),
                        const SizedBox(width: 8),
                        Text(
                          'Random',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryWhite,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // ── Info Text ──
        Text(
          'Choose the avatar style you like most',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.grey500,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  String _getStyleName(int index) {
    const styles = ['Bottts', 'Avataaars', 'Fun Emoji', 'Pixel Art', 'Lorelei'];
    return styles[index % styles.length];
  }
}