class Reply {
  final String replyId;
  final String author;
  final String content;
  final int likes;

  Reply({
    required this.replyId,
    required this.author,
    required this.content,
    required this.likes,
  });

  factory Reply.fromJson(Map<String, dynamic> json) {
    return Reply(
      replyId: json['_id'].toString(),
      author: json['author'] ?? '',
      content: json['content'] ?? '',
      likes: (json['likes'] as num?)?.toInt() ?? 0,
    );
  }
}

class Comments {
  final String postId;
  final String commentId;
  final String author;
  final String content;
  final int likes;
  final List<Reply>? replies;

  Comments({
    required this.postId,
    required this.commentId,
    required this.author,
    required this.content,
    required this.likes,
    required this.replies,
  });

  factory Comments.fromJson(Map<String, dynamic> json) {
    return Comments(
      postId: json['postId'].toString(),
      commentId: json['_id'].toString(),
      author: json['author'] ?? '',
      content: json['content'] ?? '',
      likes: (json['likes'] as num?)?.toInt() ?? 0,
      replies: (json['replies'] as List<dynamic>? ?? [])
          .map((reply) => Reply.fromJson(reply as Map<String, dynamic>))
          .toList(),
    );
  }
}
