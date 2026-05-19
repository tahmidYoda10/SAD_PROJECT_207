import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iconsax/iconsax.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../providers/post_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import '../../widgets/daily_quote_card.dart';
import '../../widgets/post_card.dart';
import '../../models/comment_model.dart';
import '../../widgets/comment_tile.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late ScrollController _scrollController;
  bool _showScrollToTop = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PostProvider>().loadPosts();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final shouldShow = _scrollController.offset > 300;
    if (shouldShow != _showScrollToTop) {
      setState(() => _showScrollToTop = shouldShow);
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.fastOutSlowIn,
    );
  }

  void _showDeleteConfirmation(BuildContext ctx, String postId) {
    showDialog(
      context: ctx,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.primaryWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titlePadding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Iconsax.trash, color: AppColors.error, size: 24),
            ),
            const SizedBox(width: 16),
            Text(
              'Delete Post?',
              style: AppTextStyles.h4.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        content: Text(
          'This action cannot be undone. Are you sure you want to remove this post?',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.grey600,
            height: 1.5,
            fontSize: 15,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Cancel',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.grey700,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogCtx);
              final postProvider = ctx.read<PostProvider>();
              final authProvider = ctx.read<AuthProvider>();

              await postProvider.deletePost(
                postId,
                authProvider.currentUser!.userId,
              );

              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Iconsax.tick_circle, color: Colors.white, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          'Post deleted successfully',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    backgroundColor: AppColors.success,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    margin: const EdgeInsets.all(16),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(
              'Delete',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primaryWhite,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(
    BuildContext context,
    PostProvider postProvider,
    dynamic post,
  ) {
    final editController = TextEditingController(text: post.content);
    bool isUpdating = false;

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.primaryWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titlePadding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryLime.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Iconsax.edit_2,
                  color: AppColors.primaryLime, size: 22),
            ),
            const SizedBox(width: 16),
            Text(
              'Edit Post',
              style: AppTextStyles.h4.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: StatefulBuilder(
            builder: (context, setState) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Update your thoughts',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.grey500,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: editController,
                  maxLines: 6,
                  maxLength: AppConstants.maxPostLength,
                  autofocus: true,
                  style: AppTextStyles.bodyMedium
                      .copyWith(height: 1.5, fontSize: 15),
                  decoration: InputDecoration(
                    hintText: 'What\'s on your mind?',
                    hintStyle:
                        AppTextStyles.inputHint.copyWith(fontSize: 15),
                    counterStyle: AppTextStyles.caption.copyWith(
                      color: AppColors.grey400,
                      fontSize: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: AppColors.grey200, width: 1.5),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: AppColors.grey200, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: AppColors.primaryLime, width: 2),
                    ),
                    filled: true,
                    fillColor: AppColors.grey50,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            style: TextButton.styleFrom(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(
              'Cancel',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.grey700,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: isUpdating
                ? null
                : () async {
                    if (editController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              const Icon(Iconsax.info_circle,
                                  color: Colors.white, size: 20),
                              const SizedBox(width: 12),
                              Text(
                                'Please write something',
                                style: AppTextStyles.bodyMedium
                                    .copyWith(color: Colors.white),
                              ),
                            ],
                          ),
                          backgroundColor: AppColors.error,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          margin: const EdgeInsets.all(16),
                        ),
                      );
                      return;
                    }

                    if (editController.text.length <
                        AppConstants.minPostLength) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              const Icon(Iconsax.info_circle,
                                  color: Colors.white, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Minimum ${AppConstants.minPostLength} characters required',
                                  style: AppTextStyles.bodyMedium
                                      .copyWith(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          backgroundColor: AppColors.error,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          margin: const EdgeInsets.all(16),
                        ),
                      );
                      return;
                    }

                    setState(() => isUpdating = true);

                    final authProvider = context.read<AuthProvider>();
                    final success = await postProvider.updatePost(
                      postId: post.postId,
                      content: editController.text.trim(),
                      userId: authProvider.currentUser!.userId,
                    );

                    if (!mounted) return;

                    setState(() => isUpdating = false);

                    if (success) {
                      Navigator.pop(dialogCtx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              const Icon(Iconsax.tick_circle,
                                  color: Colors.white, size: 20),
                              const SizedBox(width: 12),
                              Text(
                                'Post updated successfully',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          backgroundColor: AppColors.success,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          margin: const EdgeInsets.all(16),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              const Icon(Iconsax.close_circle,
                                  color: Colors.white, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  postProvider.errorMessage ??
                                      'Failed to update',
                                  style: AppTextStyles.bodyMedium
                                      .copyWith(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          backgroundColor: AppColors.error,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          margin: const EdgeInsets.all(16),
                        ),
                      );
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryLime,
              elevation: 0,
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: isUpdating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: AppColors.primaryWhite,
                      strokeWidth: 2.5,
                    ),
                  )
                : Text(
                    'Save Changes',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.primaryWhite,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                Row(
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
                        Icons.spa_rounded,
                        color: AppColors.primaryWhite,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Shanti',
                          style: AppTextStyles.h3.copyWith(
                            color: AppColors.black,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            height: 1.2,
                          ),
                        ),
                        Text(
                          'Find your peace',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.grey500,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.grey50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.grey200, width: 1),
                  ),
                  child: IconButton(
                    icon: const Icon(Iconsax.refresh, size: 20),
                    color: AppColors.grey700,
                    onPressed: () => context.read<PostProvider>().loadPosts(),
                    splashRadius: 20,
                    tooltip: 'Refresh feed',
                  ),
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
      body: Consumer2<PostProvider, AuthProvider>(
        builder: (context, postProvider, authProvider, _) {
          final currentUserId = authProvider.currentUser?.userId ?? '';

          return Stack(
            children: [
              Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 680),
                  color: AppColors.primaryWhite,
                  child: RefreshIndicator(
                    color: AppColors.primaryLime,
                    backgroundColor: AppColors.primaryWhite,
                    strokeWidth: 2.5,
                    onRefresh: () async {
                      postProvider.loadPosts();
                      await Future.delayed(const Duration(milliseconds: 500));
                    },
                    child: ListView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: DailyQuoteCard(),
                        ),
                        const SizedBox(height: 20),
                        if (postProvider.isLoading &&
                            postProvider.posts.isEmpty)
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 60),
                            child: Center(
                              child: Column(
                                children: [
                                  const SizedBox(
                                    width: 40,
                                    height: 40,
                                    child: CircularProgressIndicator(
                                      color: AppColors.primaryLime,
                                      strokeWidth: 3,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Loading posts...',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.grey500,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else if (postProvider.posts.isEmpty)
                          _buildEmptyState()
                        else
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16),
                            child: Column(
                              children: postProvider.posts.map((post) {
                                return Padding(
                                  padding: const EdgeInsets.only(
                                      bottom: 16.0),
                                  child: PostCard(
                                    key: ValueKey(post.postId),
                                    post: post,
                                    currentUserId: currentUserId,
                                    onLike: () async {
                                      if (authProvider.currentUser ==
                                          null) return;
                                      await postProvider.toggleLike(
                                        postId: post.postId,
                                        userId: currentUserId,
                                        username: authProvider
                                            .currentUser!.username,
                                        userAvatar: authProvider
                                            .currentUser!.avatarUrl,
                                        postOwnerId: post.userId,
                                      );
                                    },
                                    onComment: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => _CommentScreen(
                                            postId: post.postId,
                                            postOwnerId: post.userId,
                                            posterName: post.username,
                                          ),
                                        ),
                                      );
                                    },
                                    onShare: () async {
                                      final shareText =
                                          '${post.username}\'s thoughts:\n\n'
                                          '${post.content}\n\n'
                                          'Shared via Shanti App';
                                      await Share.share(shareText);
                                    },
                                    onEdit: post.userId == currentUserId &&
                                            post.canEdit()
                                        ? () {
                                            _showEditDialog(
                                              context,
                                              postProvider,
                                              post,
                                            );
                                          }
                                        : null,
                                    onDelete: post.userId == currentUserId
                                        ? () => _showDeleteConfirmation(
                                              context,
                                              post.postId,
                                            )
                                        : null,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ),
              if (_showScrollToTop)
                Positioned(
                  bottom: 24,
                  right: MediaQuery.of(context).size.width > 720
                      ? (MediaQuery.of(context).size.width / 2) - 320
                      : 20,
                  child: Material(
                    elevation: 4,
                    shadowColor: AppColors.primaryLime.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: _scrollToTop,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primaryLime,
                              AppColors.primaryLime.withOpacity(0.9),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Iconsax.arrow_up_3,
                          color: AppColors.primaryWhite,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.moodCalm.withOpacity(0.2),
                  AppColors.moodCalm.withOpacity(0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.moodCalm.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.spa_rounded,
              size: 56,
              color: AppColors.primaryLime,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'No posts yet',
            style: AppTextStyles.h3.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Share your thoughts and inspire the community',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.grey500,
              height: 1.6,
              fontSize: 15,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ============ COMMENT SCREEN ============
class _CommentScreen extends StatefulWidget {
  final String postId;
  final String postOwnerId;
  final String posterName;

  const _CommentScreen({
    required this.postId,
    required this.postOwnerId,
    required this.posterName,
  });

  @override
  State<_CommentScreen> createState() => _CommentScreenState();
}

class _CommentScreenState extends State<_CommentScreen> {
  late TextEditingController _commentController;
  late FocusNode _commentFocus;
  bool _isPosting = false;

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController();
    _commentFocus = FocusNode();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocus.dispose();
    super.dispose();
  }

  void _handlePostComment() async {
    final text = _commentController.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Iconsax.info_circle, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Text(
                'Write something first',
                style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    if (text.length > AppConstants.maxCommentLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Iconsax.info_circle, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Max ${AppConstants.maxCommentLength} characters allowed',
                  style:
                      AppTextStyles.bodyMedium.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    setState(() => _isPosting = true);

    final authProvider = context.read<AuthProvider>();
    final postProvider = context.read<PostProvider>();

    if (authProvider.currentUser == null) {
      setState(() => _isPosting = false);
      return;
    }

    final success = await postProvider.addComment(
      postId: widget.postId,
      userId: authProvider.currentUser!.userId,
      username: authProvider.currentUser!.username,
      userAvatar: authProvider.currentUser!.avatarUrl,
      text: text,
      postOwnerId: widget.postOwnerId,
    );

    if (!mounted) return;

    setState(() => _isPosting = false);

    if (success) {
      _commentController.clear();
      _commentFocus.unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Iconsax.tick_circle, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Text(
                'Comment added successfully',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Iconsax.close_circle, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  postProvider.errorMessage ?? 'Failed to add comment',
                  style:
                      AppTextStyles.bodyMedium.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.grey50,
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
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${widget.posterName}\'s Post',
              style: AppTextStyles.h5.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              'Comments',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.grey500,
                fontWeight: FontWeight.w500,
                fontSize: 12,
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
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 680),
            color: AppColors.primaryWhite,
            child: Column(
              children: [
                // ── Comments List ──
                Expanded(
                  child: StreamBuilder<List<CommentModel>>(
                    stream: FirebaseFirestore.instance
                        .collection('posts')
                        .doc(widget.postId)
                        .collection('comments')
                        .orderBy('timestamp', descending: false)
                        .snapshots()
                        .map((snapshot) => snapshot.docs
                            .map((doc) => CommentModel.fromDocument(doc))
                            .toList()),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 40,
                                height: 40,
                                child: CircularProgressIndicator(
                                  color: AppColors.primaryLime,
                                  strokeWidth: 3,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Loading comments...',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.grey500,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Iconsax.close_circle,
                                  size: 48,
                                  color: AppColors.error,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Error loading comments',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(28),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.moodCalm.withOpacity(0.2),
                                      AppColors.moodCalm.withOpacity(0.1),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          AppColors.moodCalm.withOpacity(0.2),
                                      blurRadius: 20,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Iconsax.message,
                                  size: 48,
                                  color: AppColors.primaryLime,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'No comments yet',
                                style: AppTextStyles.h4.copyWith(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Start the conversation...',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.grey500,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final comments = snapshot.data!;
                      final authProvider = context.read<AuthProvider>();
                      final currentUserId =
                          authProvider.currentUser?.userId ?? '';

                      return ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: comments.length,
                        separatorBuilder: (_, __) => Divider(
                          color: AppColors.grey100,
                          height: 24,
                          thickness: 1,
                        ),
                        itemBuilder: (context, index) {
                          final comment = comments[index];
                          return CommentTile(
                            comment: comment,
                            currentUserId: currentUserId,
                            postId: widget.postId,
                            onDelete: comment.userId == currentUserId
                                ? () async {
                                    final postProvider =
                                        context.read<PostProvider>();

                                    final success =
                                        await postProvider.deleteComment(
                                      postId: widget.postId,
                                      commentId: comment.commentId,
                                      userId: currentUserId,
                                    );

                                    if (mounted && success) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Row(
                                            children: [
                                              const Icon(
                                                  Iconsax.tick_circle,
                                                  color: Colors.white,
                                                  size: 20),
                                              const SizedBox(width: 12),
                                              Text(
                                                'Comment deleted',
                                                style: AppTextStyles
                                                    .bodyMedium
                                                    .copyWith(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                          backgroundColor: AppColors.success,
                                          behavior:
                                              SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10)),
                                          margin: const EdgeInsets.all(16),
                                          duration:
                                              const Duration(seconds: 2),
                                        ),
                                      );
                                    }
                                  }
                                : null,
                          );
                        },
                      );
                    },
                  ),
                ),

                // ── Comment Input Tray ──
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryWhite,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        offset: const Offset(0, -4),
                        blurRadius: 16,
                      ),
                    ],
                    border: const Border(
                      top: BorderSide(color: AppColors.grey100, width: 1),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Container(
                            constraints:
                                const BoxConstraints(maxHeight: 120),
                            decoration: BoxDecoration(
                              color: AppColors.grey50,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: AppColors.grey200, width: 1.5),
                            ),
                            child: TextField(
                              controller: _commentController,
                              focusNode: _commentFocus,
                              maxLength: AppConstants.maxCommentLength,
                              maxLines: null,
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontSize: 15,
                                height: 1.4,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Write a comment...',
                                hintStyle: AppTextStyles.inputHint
                                    .copyWith(fontSize: 15),
                                border: InputBorder.none,
                                contentPadding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                counterText: '',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Material(
                          elevation: 0,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            onTap:
                                _isPosting ? null : _handlePostComment,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: _isPosting
                                      ? [
                                          AppColors.grey300,
                                          AppColors.grey300
                                        ]
                                      : [
                                          AppColors.primaryLime,
                                          AppColors.primaryLime
                                              .withOpacity(0.9),
                                        ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: _isPosting
                                    ? []
                                    : [
                                        BoxShadow(
                                          color: AppColors.primaryLime
                                              .withOpacity(0.3),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                              ),
                              child: _isPosting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: AppColors.primaryWhite,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : const Icon(
                                      Iconsax.send_1,
                                      size: 20,
                                      color: AppColors.primaryWhite,
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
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