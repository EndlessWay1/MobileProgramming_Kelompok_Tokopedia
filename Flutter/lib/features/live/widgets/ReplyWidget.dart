import 'package:aplikasi_tokped/features/live/data/comments.dart';
import 'package:aplikasi_tokped/features/profile/presentation/pages/register_page.dart';
import 'package:aplikasi_tokped/utils.dart';
import 'package:flutter/material.dart';

class ReplyWidget extends StatefulWidget {
  final Reply reply;
  final String commandId;
  final bool isLoggedIn;

  const ReplyWidget({
    super.key,
    required this.reply,
    required this.commandId,
    required this.isLoggedIn,
  });

  @override
  State<ReplyWidget> createState() => _ReplyWidgetState();
}

class _ReplyWidgetState extends State<ReplyWidget> {
  bool finished = true;
  bool liked = false;

  Future<void> _toggleLike() async {
    if (!widget.isLoggedIn) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RegisterPage(
            onRegisterSuccess: () {
              Navigator.pop(context);
            },
          ),
        ),
      );

      return;
    }

    if (!mounted) return;

    final newLikedState = !liked;

    setState(() {
      finished = false;
      liked = newLikedState;
    });

    try {
      await likeReply(widget.commandId, widget.reply.replyId, newLikedState);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        liked = !newLikedState;
      });
    } finally {
      if (mounted) {
        setState(() {
          finished = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 48, right: 12, top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(radius: 14, child: Icon(Icons.person, size: 16)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.reply.author,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(widget.reply.content),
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
                        size: 16,
                        color: liked
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${widget.reply.likes + (liked ? 1 : 0)} likes',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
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
