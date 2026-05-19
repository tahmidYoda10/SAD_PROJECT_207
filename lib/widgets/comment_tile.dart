import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../models/comment_model.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';

class CommentTile extends StatelessWidget {
  final CommentModel comment;
  final String currentUserId;
  final String postId;
  final VoidCallback? onDelete;

  const CommentTile({
    super.key,
    required this.comment,
    required this.currentUserId,
    required this.postId,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final canDelete = comment.userId == currentUserId;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          CircleAvatar(
            radius: 18,
            backgroundImage: NetworkImage(comment.userAvatar),
            backgroundColor: Colors.grey[200],
          ),
          const SizedBox(width: 12),

          // Comment content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Comment bubble
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: comment.isPostOwner
                        ? AppColors.moodCalm.withOpacity(0.3)
                        : AppColors.grey50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: comment.isPostOwner
                          ? AppColors.primaryLime.withOpacity(0.2)
                          : AppColors.grey200,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Username + Author badge
                      Row(
                        children: [
                          Text(
                            comment.username,
                            style: AppTextStyles.username.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (comment.isPostOwner) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLime,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Author',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.primaryWhite,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Comment text
                      Text(
                        comment.text,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.grey800,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),

                // Timestamp + Delete
                Row(
                  children: [
                    Text(
                      timeago.format(
                        comment.timestamp,
                        locale: 'en_short',
                      ),
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 12,
                        color: AppColors.grey500,
                      ),
                    ),
                    if (canDelete) ...[
                      const SizedBox(width: 16),
                      GestureDetector(
                        onTap: onDelete,
                        child: Text(
                          'Delete',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}