import 'package:aplikasi_tokped/features/live/data/comments.dart';
import 'package:aplikasi_tokped/features/live/widgets/ReplyWidget.dart';
import 'package:aplikasi_tokped/features/profile/presentation/pages/register_page.dart';
import 'package:aplikasi_tokped/utils.dart';
import 'package:flutter/material.dart';

class Commentwidget extends StatefulWidget {
  final Comments comment;
  final bool isExpanded;
  final bool isReplying;
  final VoidCallback onReply;
  final VoidCallback onToggleReplies;

  final bool isLoggedIn;

  const Commentwidget({
    super.key,
    required this.comment,
    required this.isExpanded,
    required this.isReplying,
    required this.onReply,
    required this.onToggleReplies,
    required this.isLoggedIn,
  });

  @override
  State<Commentwidget> createState() => _CommentwidgetState();
}

class _CommentwidgetState extends State<Commentwidget> {
  bool liked = false;
  bool finished = true;

  Future<void> _toggleLike() async {
    if (!widget.isLoggedIn) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              RegisterPage(onRegisterSuccess: () => Navigator.pop(context)),
        ),
      );
      return;
    }

    final newLikedState = !liked;

    setState(() {
      finished = false;
      liked = newLikedState;
    });

    try {
      await likeComment(widget.comment.commentId, newLikedState);
    } catch (e) {
      if (!mounted) return;

      setState(() => liked = !newLikedState);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to like comment: $e')));
    } finally {
      if (mounted) setState(() => finished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final replies = widget.comment.replies ?? [];

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ), // was 12
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(child: Icon(Icons.person)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.comment.author,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(widget.comment.content),
                    Row(
                      children: [
                        IconButton(
                          onPressed: finished ? _toggleLike : null,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          icon: Icon(
                            liked
                                ? Icons.thumb_up_alt_rounded
                                : Icons.thumb_up_alt_outlined,
                            size: 18,
                            color: liked
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                          ),
                        ),
                        Text(
                          '${widget.comment.likes + (liked ? 1 : 0)} likes',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(width: 16),
                        InkWell(
                          onTap: widget.onReply,
                          child: Text(
                            'Reply',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (replies.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 48, top: 2),
              child: InkWell(
                onTap: widget.onToggleReplies,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.isExpanded
                          ? 'Hide replies'
                          : 'See ${replies.length} ${replies.length == 1 ? 'reply' : 'replies'}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          if (widget.isExpanded)
            ...replies.map(
              (Reply i) => ReplyWidget(
                reply: i,
                commandId: widget.comment.commentId,
                isLoggedIn: widget.isLoggedIn,
              ),
            ),

          if (widget.isReplying)
            Padding(
              padding: const EdgeInsets.only(left: 48, top: 8),
              child: Text(
                'Replying to ${widget.comment.author}',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
