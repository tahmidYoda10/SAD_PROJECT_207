import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iconsax/iconsax.dart';
import '../../providers/auth_provider.dart';
import '../../providers/post_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import '../../utils/mood_icons.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/mood_selector.dart';
import '../../widgets/kabootor_animation.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  late TextEditingController _contentController;
  late FocusNode _contentFocus;
  String _selectedMood = AppConstants.moodKeys.first;
  bool _isPosting = false;
  bool _showAnimation = false;
  int _charCount = 0;

  @override
  void initState() {
    super.initState();
    _contentController = TextEditingController();
    _contentFocus = FocusNode();
    _contentController.addListener(_onTextChanged);
    _contentFocus.addListener(() => setState(() {}));
  }

  void _onTextChanged() {
    setState(() => _charCount = _contentController.text.length);
  }

  @override
  void dispose() {
    _contentController.removeListener(_onTextChanged);
    _contentController.dispose();
    _contentFocus.dispose();
    super.dispose();
  }

  Future<void> _handleCreatePost() async {
    final content = _contentController.text.trim();

    if (content.isEmpty) {
      _showError('Please write something');
      return;
    }
    if (content.length < AppConstants.minPostLength) {
      _showError('Minimum ${AppConstants.minPostLength} characters required');
      return;
    }
    if (content.length > AppConstants.maxPostLength) {
      _showError('Maximum ${AppConstants.maxPostLength} characters allowed');
      return;
    }

    setState(() => _isPosting = true);

    final authProvider = context.read<AuthProvider>();
    final postProvider = context.read<PostProvider>();

    if (authProvider.currentUser == null) {
      _showError('Please log in first');
      setState(() => _isPosting = false);
      return;
    }

    final success = await postProvider.createPost(
      userId: authProvider.currentUser!.userId,
      username: authProvider.currentUser!.username,
      userAvatar: authProvider.currentUser!.avatarUrl,
      content: content,
      mood: _selectedMood,
    );

    if (!mounted) return;
    setState(() => _isPosting = false);

    if (success) {
      setState(() => _showAnimation = true);
    } else {
      _showError(postProvider.errorMessage ?? 'Failed to create post');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Iconsax.info_circle, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                msg,
                style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Iconsax.tick_circle, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                msg,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onAnimationComplete() {
    setState(() {
      _showAnimation = false;
      _charCount = 0;
      _selectedMood = AppConstants.moodKeys.first;
    });
    _contentController.clear();
    _showSuccess('Post shared successfully!');
  }

  @override
  Widget build(BuildContext context) {
    if (_showAnimation) {
      return Scaffold(
        backgroundColor: AppColors.primaryWhite,
        body: KabootorAnimation(onComplete: _onAnimationComplete),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.grey50,
      appBar: AppBar(
        backgroundColor: AppColors.primaryWhite,
        elevation: 0,
        toolbarHeight: 70,
        automaticallyImplyLeading: false,
        flexibleSpace: SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryLime,
                        AppColors.primaryLime.withOpacity(0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryLime.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Iconsax.edit_2,
                    color: AppColors.primaryWhite,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Create Post',
                      style: AppTextStyles.h4.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        height: 1.2,
                      ),
                    ),
                    Text(
                      'Share your thoughts',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.grey500,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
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
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 680),
            color: AppColors.primaryWhite,
            child: Column(
              children: [
                // ── Scrollable content ──
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── User Info Header Card ──
                        Consumer<AuthProvider>(
                          builder: (context, authProvider, _) {
                            final user = authProvider.currentUser;
                            if (user == null) return const SizedBox();
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.grey50,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.grey200,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(2.5),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.primaryLime,
                                          AppColors.primaryLime.withOpacity(0.7),
                                        ],
                                      ),
                                    ),
                                    child: CircleAvatar(
                                      radius: 22,
                                      backgroundImage: NetworkImage(user.avatarUrl),
                                      backgroundColor: AppColors.grey200,
                                      onBackgroundImageError: (_, __) {},
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          user.username,
                                          style: AppTextStyles.username.copyWith(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.primaryLime.withOpacity(0.12),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Iconsax.global,
                                                    size: 11,
                                                    color: AppColors.primaryLime,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    'Visible to everyone',
                                                    style: AppTextStyles.caption.copyWith(
                                                      color: AppColors.primaryLime,
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Current mood badge
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.getMoodColor(_selectedMood),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.getMoodAccent(_selectedMood),
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.getMoodColor(_selectedMood)
                                              .withOpacity(0.4),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      MoodIcons.getIcon(_selectedMood),
                                      size: 22,
                                      color: AppColors.getMoodAccent(_selectedMood),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),

                        // ── Text Area ──
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: AppColors.grey50,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: _contentFocus.hasFocus
                                  ? AppColors.primaryLime
                                  : AppColors.grey200,
                              width: _contentFocus.hasFocus ? 2 : 1.5,
                            ),
                            boxShadow: _contentFocus.hasFocus
                                ? [
                                    BoxShadow(
                                      color: AppColors.primaryLime.withOpacity(0.08),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : [],
                          ),
                          child: TextField(
                            controller: _contentController,
                            focusNode: _contentFocus,
                            maxLines: 8,
                            maxLength: AppConstants.maxPostLength,
                            keyboardType: TextInputType.multiline,
                            style: AppTextStyles.postContent.copyWith(
                              color: AppColors.black,
                              fontSize: 15,
                              height: 1.6,
                            ),
                            cursorColor: AppColors.primaryLime,
                            decoration: InputDecoration(
                              hintText: "What's on your mind? No one will judge you here...",
                              hintStyle: AppTextStyles.inputHint.copyWith(
                                fontSize: 15,
                                height: 1.6,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.all(16),
                              counterStyle: AppTextStyles.caption.copyWith(
                                color: _charCount > AppConstants.maxPostLength * 0.9
                                    ? AppColors.warning
                                    : AppColors.grey400,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),

                        // ── Progress Bar ──
                        const SizedBox(height: 10),
                        _CharProgressBar(
                          current: _charCount,
                          max: AppConstants.maxPostLength,
                        ),
                        const SizedBox(height: 24),

                        // ── Section Label ──
                        Row(
                          children: [
                            Container(
                              width: 3,
                              height: 18,
                              decoration: BoxDecoration(
                                color: AppColors.primaryLime,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'How are you feeling?',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppColors.grey800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // ── Mood Selector ──
                        MoodSelector(
                          selectedMood: _selectedMood,
                          onMoodSelected: (mood) =>
                              setState(() => _selectedMood = mood),
                        ),
                        const SizedBox(height: 24),

                    
                        const _TipsCard(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),

                // ── Fixed Bottom Button ──
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  decoration: BoxDecoration(
                    color: AppColors.primaryWhite,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        offset: const Offset(0, -4),
                        blurRadius: 16,
                      ),
                    ],
                    border: const Border(
                      top: BorderSide(color: AppColors.grey100, width: 1),
                    ),
                  ),
                  child: Consumer<PostProvider>(
                    builder: (context, postProvider, _) {
                      final canPost = _charCount >= AppConstants.minPostLength &&
                          _charCount <= AppConstants.maxPostLength;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Character hint
                          if (_charCount < AppConstants.minPostLength &&
                              _charCount > 0)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Iconsax.info_circle,
                                    size: 14,
                                    color: AppColors.grey500,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${AppConstants.minPostLength - _charCount} more characters needed',
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.grey500,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          CustomButton(
                            label: 'Share Post',
                            icon: Iconsax.send_1,
                            isLoading: _isPosting || postProvider.isLoading,
                            disabled: !canPost,
                            onPressed: canPost ? _handleCreatePost : null,
                          ),
                        ],
                      );
                    },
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

// ── Char Progress Bar ──
class _CharProgressBar extends StatelessWidget {
  final int current;
  final int max;

  const _CharProgressBar({required this.current, required this.max});

  @override
  Widget build(BuildContext context) {
    final progress = (current / max).clamp(0.0, 1.0);
    final isNear = progress > 0.85;
    final isOver = current > max;

    final color = isOver
        ? AppColors.error
        : isNear
            ? AppColors.warning
            : AppColors.primaryLime;

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.grey200,
              color: color,
              minHeight: 5,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '$current/$max',
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Tips Card ──
class _TipsCard extends StatelessWidget {
  const _TipsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.moodCalm.withOpacity(0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.primaryLime.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primaryLime.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Iconsax.lamp_on,
                  size: 16,
                  color: AppColors.primaryLime,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Posting Tips',
                style: AppTextStyles.bodySmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.grey800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _TipItem(
            icon: Iconsax.heart,
            text: 'Be honest and authentic',
          ),
          const _TipItem(
            icon: Iconsax.people,
            text: 'Respect others in the community',
          ),
          const _TipItem(
            icon: Iconsax.shield_tick,
            text: 'Avoid negative or harmful content',
          ),
        ],
      ),
    );
  }
}

class _TipItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _TipItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.primaryLime.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              size: 13,
              color: AppColors.primaryLime,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.grey700,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}