import 'package:cloud_firestore/cloud_firestore.dart';

/// A comment on a post. One per user per post.
class Comment {
  const Comment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.body,
    required this.createdAt,
    this.authorDisplayName,
  });

  final String id;
  final String postId;
  final String authorId;
  final String body;
  final DateTime createdAt;
  /// Human-readable author name; use "anonymous" when null.
  final String? authorDisplayName;

  factory Comment.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Comment(
      id: doc.id,
      postId: data['postId'] as String,
      authorId: data['authorId'] as String,
      body: data['body'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      authorDisplayName: data['authorDisplayName'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'postId': postId,
      'authorId': authorId,
      'body': body,
      'createdAt': Timestamp.fromDate(createdAt),
      'authorDisplayName': authorDisplayName,
    };
  }
}
