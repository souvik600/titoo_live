// lib/app/modules/live/widgets/live_comments_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/live_controller.dart';
import '../../../data/models/live_comment_model.dart';

class LiveCommentsWidget extends StatelessWidget {
  final LiveController controller;
  final double? height;
  final bool showInputField;

  const LiveCommentsWidget({
    required this.controller,
    this.height,
    this.showInputField = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Comments List
        SizedBox(
          height: height ?? 200.h,
          child: Obx(() {
            if (controller.comments.isEmpty) {
              return _buildEmptyState();
            }

            return ShaderMask(
              shaderCallback: (Rect bounds) {
                return LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.white,
                    Colors.white,
                  ],
                  stops: const [0.0, 0.2, 1.0],
                ).createShader(bounds);
              },
              blendMode: BlendMode.dstIn,
              child: ListView.builder(
                controller: controller.commentScrollController,
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                itemCount: controller.comments.length,
                itemBuilder: (context, index) {
                  final comment = controller.comments[index];
                  return _AnimatedCommentItem(
                    comment: comment,
                    index: index,
                  );
                },
              ),
            );
          }),
        ),

        // Input field (optional)
        if (showInputField) ...[
          SizedBox(height: 8.h),
          _buildCommentInput(),
        ],
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            color: Colors.white30,
            size: 40.sp,
          ),
          SizedBox(height: 8.h),
          Text(
            'No comments yet',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Be the first to say something!',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 12.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentInput() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w),
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(25.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller.commentController,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.sp,
              ),
              decoration: InputDecoration(
                hintText: 'Say something...',
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 14.sp,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 12.h,
                ),
              ),
              onSubmitted: (_) => controller.sendComment(),
              textInputAction: TextInputAction.send,
            ),
          ),
          Obx(() => _buildSendButton()),
        ],
      ),
    );
  }

  Widget _buildSendButton() {
    final isLoading = controller.isSendingComment.value;
    final hasText = controller.commentController.text.trim().isNotEmpty;

    return GestureDetector(
      onTap: isLoading ? null : controller.sendComment,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 40.w,
        height: 40.h,
        margin: EdgeInsets.only(right: 4.w),
        decoration: BoxDecoration(
          gradient: hasText || isLoading
              ? const LinearGradient(
            colors: [Color(0xFF8C0B1A), Color(0xFFB91C3A)],
          )
              : null,
          color: hasText || isLoading ? null : Colors.grey[700],
          shape: BoxShape.circle,
        ),
        child: isLoading
            ? Padding(
          padding: EdgeInsets.all(10.w),
          child: const CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2,
          ),
        )
            : Icon(
          Icons.send_rounded,
          color: Colors.white,
          size: 18.sp,
        ),
      ),
    );
  }
}

// ═══════════════════════ ANIMATED COMMENT ITEM ═════════════════════════════

class _AnimatedCommentItem extends StatefulWidget {
  final LiveCommentModel comment;
  final int index;

  const _AnimatedCommentItem({
    required this.comment,
    required this.index,
  });

  @override
  State<_AnimatedCommentItem> createState() => _AnimatedCommentItemState();
}

class _AnimatedCommentItemState extends State<_AnimatedCommentItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(-0.3, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: EdgeInsets.only(bottom: 8.h),
          child: _CommentItem(comment: widget.comment),
        ),
      ),
    );
  }
}

// ═══════════════════════ COMMENT ITEM ══════════════════════════════════════

class _CommentItem extends StatelessWidget {
  final LiveCommentModel comment;

  const _CommentItem({required this.comment});

  @override
  Widget build(BuildContext context) {
    return _buildCommentByType();
  }

  Widget _buildCommentByType() {
    switch (comment.type) {
      case CommentType.join:
        return _JoinComment(comment: comment);
      case CommentType.leave:
        return _LeaveComment(comment: comment);
      case CommentType.system:
        return _SystemComment(comment: comment);
      case CommentType.gift:
        return _GiftComment(comment: comment);
      case CommentType.text:
      default:
        return _TextComment(comment: comment);
    }
  }
}

// ═══════════════════════ TEXT COMMENT ══════════════════════════════════════

class _TextComment extends StatelessWidget {
  final LiveCommentModel comment;

  const _TextComment({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar
          _buildAvatar(),
          SizedBox(width: 8.w),
          // Content
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Username row
                _buildUsernameRow(),
                SizedBox(height: 2.h),
                // Message
                Text(
                  comment.message,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: comment.isHost
              ? const Color(0xFF850615)
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: CircleAvatar(
        radius: 14.r,
        backgroundColor: _getAvatarColor(comment.userName),
        backgroundImage: comment.avatarUrl != null && comment.avatarUrl!.isNotEmpty
            ? NetworkImage(comment.avatarUrl!)
            : null,
        child: comment.avatarUrl == null || comment.avatarUrl!.isEmpty
            ? Text(
          comment.userName.isNotEmpty
              ? comment.userName[0].toUpperCase()
              : '?',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12.sp,
            fontWeight: FontWeight.bold,
          ),
        )
            : null,
      ),
    );
  }

  Widget _buildUsernameRow() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Host badge (before name)
        if (comment.isHost) ...[
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8C0B1A), Color(0xFFB91C3A)],
              ),
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.mic,
                  color: Colors.white,
                  size: 8.sp,
                ),
                SizedBox(width: 2.w),
                Text(
                  'HOST',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 8.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 6.w),
        ],
        // Username
        Flexible(
          child: Text(
            comment.userName,
            style: TextStyle(
              color: comment.isHost ? const Color(0xFFFF6B6B) : Colors.amber,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        // Timestamp
        SizedBox(width: 6.w),
        Text(
          _formatTime(comment.timestamp),
          style: TextStyle(
            color: Colors.white38,
            fontSize: 10.sp,
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inSeconds < 60) {
      return 'now';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h';
    } else {
      return '${diff.inDays}d';
    }
  }

  Color _getAvatarColor(String name) {
    final colors = [
      const Color(0xFFE91E63),
      const Color(0xFF9C27B0),
      const Color(0xFF673AB7),
      const Color(0xFF3F51B5),
      const Color(0xFF2196F3),
      const Color(0xFF00BCD4),
      const Color(0xFF009688),
      const Color(0xFF4CAF50),
      const Color(0xFFFF9800),
      const Color(0xFFFF5722),
    ];
    return colors[name.hashCode.abs() % colors.length];
  }
}

// ═══════════════════════ JOIN COMMENT ══════════════════════════════════════

class _JoinComment extends StatelessWidget {
  final LiveCommentModel comment;

  const _JoinComment({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.green.withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.waving_hand,
              color: Colors.green[300],
              size: 14.sp,
            ),
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: comment.userName,
                    style: TextStyle(
                      color: Colors.green[300],
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(
                    text: ' joined the live',
                    style: TextStyle(
                      color: Colors.green[200],
                      fontSize: 12.sp,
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

// ═══════════════════════ LEAVE COMMENT ═════════════════════════════════════

class _LeaveComment extends StatelessWidget {
  final LiveCommentModel comment;

  const _LeaveComment({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.logout,
            color: Colors.grey[400],
            size: 14.sp,
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              '${comment.userName} left',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 12.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════ SYSTEM COMMENT ════════════════════════════════════

class _SystemComment extends StatelessWidget {
  final LiveCommentModel comment;

  const _SystemComment({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.amber.withValues(alpha: 0.3),
            Colors.orange.withValues(alpha: 0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.amber.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.campaign,
              color: Colors.amber,
              size: 16.sp,
            ),
          ),
          SizedBox(width: 10.w),
          Flexible(
            child: Text(
              comment.message,
              style: TextStyle(
                color: Colors.amber[100],
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════ GIFT COMMENT ══════════════════════════════════════

class _GiftComment extends StatefulWidget {
  final LiveCommentModel comment;

  const _GiftComment({required this.comment});

  @override
  State<_GiftComment> createState() => _GiftCommentState();
}

class _GiftCommentState extends State<_GiftComment>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.8, end: 1.1)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.1, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 70,
      ),
    ]).animate(_controller);

    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.purple.withValues(alpha: 0.6),
                  Colors.pink.withValues(alpha: 0.5),
                  Colors.amber.withValues(alpha: 0.4),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: Colors.amber.withValues(alpha: 0.6),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withValues(alpha: 0.3 * _glowAnimation.value),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
                BoxShadow(
                  color: Colors.purple.withValues(alpha: 0.2 * _glowAnimation.value),
                  blurRadius: 20,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Gift icon with animation
                _buildGiftIcon(),
                SizedBox(width: 10.w),
                // Content
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.comment.userName,
                        style: TextStyle(
                          color: Colors.amber[200],
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        widget.comment.message,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGiftIcon() {
    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.3),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.amber.withValues(alpha: 0.4),
            blurRadius: 8,
          ),
        ],
      ),
      child: Icon(
        Icons.card_giftcard,
        color: Colors.amber,
        size: 22.sp,
      ),
    );
  }
}

// ═══════════════════════ PINNED COMMENT WIDGET ═════════════════════════════

class PinnedCommentWidget extends StatelessWidget {
  final String message;
  final String? userName;
  final VoidCallback? onClose;

  const PinnedCommentWidget({
    required this.message,
    this.userName,
    this.onClose,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF850615).withValues(alpha: 0.9),
            const Color(0xFFB91C3A).withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF850615).withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Pin icon
          Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.push_pin,
              color: Colors.white,
              size: 14.sp,
            ),
          ),
          SizedBox(width: 10.w),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (userName != null)
                  Text(
                    userName!,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                Text(
                  message,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Close button
          if (onClose != null)
            GestureDetector(
              onTap: onClose,
              child: Icon(
                Icons.close,
                color: Colors.white70,
                size: 18.sp,
              ),
            ),
        ],
      ),
    );
  }
}

// ═══════════════════════ TYPING INDICATOR ══════════════════════════════════

class TypingIndicatorWidget extends StatefulWidget {
  final List<String> typingUsers;

  const TypingIndicatorWidget({
    required this.typingUsers,
    super.key,
  });

  @override
  State<TypingIndicatorWidget> createState() => _TypingIndicatorWidgetState();
}

class _TypingIndicatorWidgetState extends State<TypingIndicatorWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.typingUsers.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animated dots
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Row(
                children: List.generate(3, (index) {
                  final delay = index * 0.2;
                  final value = (_controller.value + delay) % 1.0;
                  final opacity = (value < 0.5)
                      ? 0.3 + (value * 1.4)
                      : 1.0 - ((value - 0.5) * 1.4);

                  return Container(
                    margin: EdgeInsets.symmetric(horizontal: 2.w),
                    width: 6.w,
                    height: 6.w,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: opacity.clamp(0.3, 1.0)),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              );
            },
          ),
          SizedBox(width: 8.w),
          // Text
          Flexible(
            child: Text(
              _getTypingText(),
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12.sp,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getTypingText() {
    if (widget.typingUsers.length == 1) {
      return '${widget.typingUsers.first} is typing...';
    } else if (widget.typingUsers.length == 2) {
      return '${widget.typingUsers[0]} and ${widget.typingUsers[1]} are typing...';
    } else {
      return 'Several people are typing...';
    }
  }
}