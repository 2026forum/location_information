import 'package:cloud_firestore/cloud_firestore.dart';

/// Domain model for a post. At least one of [title], [content], or [link] must be non-empty.
/// [scoreLimit] when set (0 to -6): post is auto-deleted when score reaches this value via downvotes.
class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.createdAt,
    this.title,
    this.content,
    this.link,
    this.upvotedBy = const [],
    this.downvotedBy = const [],
    this.commentCount = 0,
    this.authorDisplayName,
    this.scoreLimit,
  });

  final String id;
  final String authorId;
  final DateTime createdAt;
  /// Human-readable author name; use "anonymous" when null.
  final String? authorDisplayName;
  final String? title;
  final String? content;
  final String? link;
  final List<String> upvotedBy;
  final List<String> downvotedBy;
  final int commentCount;
  /// When score reaches this value (0 to -6), post is auto-deleted. Null = no limit.
  final int? scoreLimit;

  int get score => upvotedBy.length - downvotedBy.length;

  factory Post.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final createdAtRaw = data['createdAt'];
    return Post(
      id: doc.id,
      authorId: data['authorId'] as String,
      createdAt: createdAtRaw is Timestamp
          ? createdAtRaw.toDate()
          : DateTime.now(),
      title: data['title'] as String?,
      content: data['content'] as String?,
      link: data['link'] as String?,
      upvotedBy: List<String>.from(data['upvotedBy'] ?? []),
      downvotedBy: List<String>.from(data['downvotedBy'] ?? []),
      commentCount: (data['commentCount'] as num?)?.toInt() ?? 0,
      authorDisplayName: data['authorDisplayName'] as String?,
      scoreLimit: (data['scoreLimit'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'authorId': authorId,
      'createdAt': Timestamp.fromDate(createdAt),
      'title': title,
      'content': content,
      'link': link,
      'upvotedBy': upvotedBy,
      'downvotedBy': downvotedBy,
      'commentCount': commentCount,
      'authorDisplayName': authorDisplayName,
      if (scoreLimit != null) 'scoreLimit': scoreLimit,
    };
  }

  Post copyWith({
    String? id,
    String? authorId,
    DateTime? createdAt,
    String? title,
    String? content,
    String? link,
    List<String>? upvotedBy,
    List<String>? downvotedBy,
    int? commentCount,
    String? authorDisplayName,
    int? scoreLimit,
  }) {
    return Post(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      createdAt: createdAt ?? this.createdAt,
      title: title ?? this.title,
      content: content ?? this.content,
      link: link ?? this.link,
      upvotedBy: upvotedBy ?? this.upvotedBy,
      downvotedBy: downvotedBy ?? this.downvotedBy,
      commentCount: commentCount ?? this.commentCount,
      authorDisplayName: authorDisplayName ?? this.authorDisplayName,
      scoreLimit: scoreLimit ?? this.scoreLimit,
    );
  }
}
