import 'package:aplikasi_tokped/features/live/widgets/CommentSkeleton.dart';
import 'package:aplikasi_tokped/features/live/data/comments.dart';
import 'package:aplikasi_tokped/features/live/widgets/CommentWidget.dart';
import 'package:aplikasi_tokped/features/profile/data/secure_storage.dart';
import 'package:aplikasi_tokped/features/profile/presentation/pages/register_page.dart';
import 'package:aplikasi_tokped/utils.dart';
import 'package:flutter/material.dart';

class CommentsSheet extends StatefulWidget {
  final String reelId;
  final ScrollController scrollController;

  const CommentsSheet({
    super.key,
    required this.reelId,
    required this.scrollController,
  });

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final _input = TextEditingController();
  late Future<List<Comments>> _comments;
  late Future<Map<String, String>> user;
  late Future<List<dynamic>> _loadData;

  String? replyingToCommentId;

  final Set<String> expandedReplies = {};

  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _comments = fetchComments(widget.reelId); // temp
    user = ProfileStorage.getProfile();

    _loadData = Future.wait<dynamic>([_comments, user]);
  }

  Future<void> reloadComments() async {
    final newFuture = fetchComments(widget.reelId);

    setState(() {
      _comments = newFuture;
      _loadData = Future.wait<dynamic>([_comments, user]);
    });

    await newFuture;
  }

  void startReply(String commentId) {
    setState(() {
      replyingToCommentId = commentId;
    });
  }

  void cancelReply() {
    setState(() {
      replyingToCommentId = null;
    });
    _input.clear();
  }

  // API temp
  Future<void> _send() async {
    final content = _input.text.trim();

    if (content.isEmpty || _sending) return;

    setState(() {
      _sending = true;
    });
    try {
      final users = await user;

      if (!mounted) return;

      final author = users['username']?.trim() ?? '';

      if (author.isEmpty) {
        if (!context.mounted) return;
        Navigator.push(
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

      if (replyingToCommentId != null) {
        await makeReply(replyingToCommentId!, author, content);
      } else {
        await makeComments(widget.reelId, author, content);
      }

      if (!mounted) return;

      _input.clear();

      setState(() {
        replyingToCommentId = null;
      });

      await reloadComments();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to send: $error')));
    } finally {
      if (mounted) {
        setState(() {
          _sending = false;
        });
      }
    }
  }

  void toggleReplies(String commentId) {
    setState(() {
      if (expandedReplies.contains(commentId)) {
        expandedReplies.remove(commentId);
      } else {
        expandedReplies.add(commentId);
      }
    });
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isReplying = replyingToCommentId != null;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      // lifts the input above the keyboard
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Comments',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _loadData,
              builder: (context, snap) {
                if (snap.hasError) {
                  return const Center(child: Text('Failed to load comments'));
                }
                if (!snap.hasData) {
                  return CommentSkeleton(controller: widget.scrollController);
                }
                final items = snap.data![0] as List<Comments>;
                final currUser = snap.data![1] as Map<String, String>;
                final username = currUser['username'] ?? '';

                if (items.isEmpty) {
                  return const Center(child: Text('No comments yet'));
                }

                return ListView.builder(
                  controller: widget.scrollController,
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final comment = items[i];

                    return Commentwidget(
                      isLoggedIn: username.isNotEmpty,
                      comment: comment,
                      isExpanded: expandedReplies.contains(comment.commentId),
                      isReplying: replyingToCommentId == comment.commentId,
                      onReply: () => startReply(comment.commentId),
                      onToggleReplies: () => toggleReplies(comment.commentId),
                    );
                  },
                );
              },
            ),
          ),
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isReplying)
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Replying to comment',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        IconButton(
                          onPressed: cancelReply,
                          icon: const Icon(Icons.close, size: 18),
                        ),
                      ],
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _input,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: InputDecoration(
                            hintText: isReplying
                                ? 'Write a reply...'
                                : 'Add a comment...',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _sending ? null : _send,
                        icon: _sending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send),
                      ),
                    ],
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
