import 'package:cloud_firestore/cloud_firestore.dart';

import '../auth/auth_service.dart';
import 'models/comment.dart';
import 'models/post.dart';

/// Firestore collection names. Centralized for consistency.
abstract final class FirestoreCollections {
  static const String posts = 'posts';
  static const String comments = 'comments';
}

/// Post field constraints.
abstract final class PostConstraints {
  static const int maxTitleLength = 29;
  static const int scoreLimitMin = -6;
  static const int scoreLimitMax = 0;
}

/// Handles CRUD for posts and comments.
class PostsService {
  PostsService._();
  static final PostsService instance = PostsService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _posts =>
      _firestore.collection(FirestoreCollections.posts);

  /// Creates a post. At least one of title, content, or link must be non-empty.
  /// [link] must be valid and safe per [LinkValidator].
  /// [scoreLimit] 0 to -6: post is auto-deleted when score reaches this via downvotes.
  Future<Post> createPost({
    String? title,
    String? content,
    String? link,
    required int scoreLimit,
  }) async {
    final uid = AuthService.instance.currentUserId;
    if (uid == null) throw StateError('User must be signed in');

    final trimmedTitle = title?.trim();
    final trimmedContent = content?.trim();
    final trimmedLink = link?.trim();

    final hasTitle = trimmedTitle != null && trimmedTitle.isNotEmpty;
    final hasContent = trimmedContent != null && trimmedContent.isNotEmpty;
    final hasLink = trimmedLink != null && trimmedLink.isNotEmpty;

    if (!hasTitle && !hasContent && !hasLink) {
      throw ArgumentError('At least one of title, content, or link is required');
    }
    if (hasTitle && trimmedTitle.length > PostConstraints.maxTitleLength) {
      throw ArgumentError('Title must be ${PostConstraints.maxTitleLength} characters or less');
    }
    if (scoreLimit < PostConstraints.scoreLimitMin || scoreLimit > PostConstraints.scoreLimitMax) {
      throw ArgumentError('scoreLimit must be between ${PostConstraints.scoreLimitMin} and ${PostConstraints.scoreLimitMax}');
    }

    final authorDisplayName = AuthService.instance.currentUserDisplayName;
    final doc = await _posts.add({
      'authorId': uid,
      'authorDisplayName': authorDisplayName,
      'createdAt': FieldValue.serverTimestamp(),
      'title': hasTitle ? trimmedTitle : null,
      'content': hasContent ? trimmedContent : null,
      'link': hasLink ? trimmedLink : null,
      'upvotedBy': <String>[],
      'downvotedBy': <String>[],
      'commentCount': 0,
      'scoreLimit': scoreLimit,
    });

    final snapshot = await doc.get();
    return Post.fromFirestore(snapshot);
  }

  Stream<List<Post>> streamPosts() {
    return _posts
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => Post.fromFirestore(d))
            .toList());
  }

  Future<Post?> getPost(String id) async {
    final doc = await _posts.doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return Post.fromFirestore(doc);
  }

  Stream<Post?> streamPost(String id) {
    return _posts.doc(id).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return Post.fromFirestore(doc);
    });
  }

  Future<void> upvote(String postId) async {
    final uid = AuthService.instance.currentUserId;
    if (uid == null) return;

    await _firestore.runTransaction((tx) async {
      final ref = _posts.doc(postId);
      final snap = await tx.get(ref);
      if (!snap.exists) return;

      final data = snap.data()!;
      final upvoted = List<String>.from(data['upvotedBy'] ?? []);
      final downvoted = List<String>.from(data['downvotedBy'] ?? []);

      if (upvoted.contains(uid)) {
        upvoted.remove(uid);
      } else {
        upvoted.add(uid);
        downvoted.remove(uid);
      }

      tx.update(ref, {'upvotedBy': upvoted, 'downvotedBy': downvoted});
    });
  }

  Future<void> downvote(String postId) async {
    final uid = AuthService.instance.currentUserId;
    if (uid == null) return;

    await _firestore.runTransaction((tx) async {
      final ref = _posts.doc(postId);
      final snap = await tx.get(ref);
      if (!snap.exists) return;

      final data = snap.data()!;
      final upvoted = List<String>.from(data['upvotedBy'] ?? []);
      final downvoted = List<String>.from(data['downvotedBy'] ?? []);
      final scoreLimit = (data['scoreLimit'] as num?)?.toInt();

      if (downvoted.contains(uid)) {
        downvoted.remove(uid);
      } else {
        downvoted.add(uid);
        upvoted.remove(uid);
      }

      final newScore = upvoted.length - downvoted.length;
      final shouldDelete = scoreLimit != null && newScore <= scoreLimit;

      tx.update(ref, {'upvotedBy': upvoted, 'downvotedBy': downvoted});

      if (shouldDelete) {
        final commentsRef = _comments(postId);
        final commentsSnap = await tx.get(commentsRef);
        for (final doc in commentsSnap.docs) {
          tx.delete(doc.reference);
        }
        tx.delete(ref);
      }
    });
  }

  /// Comments subcollection keyed by authorId to enforce one comment per user per post.
  CollectionReference<Map<String, dynamic>> _comments(String postId) =>
      _posts.doc(postId).collection(FirestoreCollections.comments);

  Stream<List<Comment>> streamComments(String postId) {
    return _comments(postId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => Comment.fromFirestore(d))
            .toList());
  }

  /// Fetches the current user's comment for a post. Returns null if none.
  Future<Comment?> getUserComment(String postId) async {
    final uid = AuthService.instance.currentUserId;
    if (uid == null) return null;

    final doc = await _comments(postId).doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return Comment.fromFirestore(doc);
  }

  /// Adds a comment. Enforces one comment per user per post (uses authorId as doc id).
  Future<Comment> addComment(String postId, String body) async {
    final uid = AuthService.instance.currentUserId;
    if (uid == null) throw StateError('User must be signed in');

    final ref = _comments(postId).doc(uid);
    final existing = await ref.get();
    if (existing.exists) {
      throw StateError('User already has a comment on this post');
    }

    final authorDisplayName = AuthService.instance.currentUserDisplayName;
    final postRef = _posts.doc(postId);
    await _firestore.runTransaction((tx) async {
      tx.set(ref, {
        'postId': postId,
        'authorId': uid,
        'authorDisplayName': authorDisplayName,
        'body': body.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      tx.update(postRef, {'commentCount': FieldValue.increment(1)});
    });

    final snap = await ref.get();
    return Comment.fromFirestore(snap);
  }

  /// Updates the current user's existing comment.
  Future<Comment> updateComment(String postId, String body) async {
    final uid = AuthService.instance.currentUserId;
    if (uid == null) throw StateError('User must be signed in');

    final ref = _comments(postId).doc(uid);
    final existing = await ref.get();
    if (!existing.exists) {
      throw StateError('No existing comment to update');
    }

    final authorDisplayName = AuthService.instance.currentUserDisplayName;
    await ref.update({
      'body': body.trim(),
      'authorDisplayName': authorDisplayName,
    });

    final snap = await ref.get();
    return Comment.fromFirestore(snap);
  }

  /// Deletes a post and all its comments. Only the author can delete.
  Future<void> deletePost(String postId) async {
    final uid = AuthService.instance.currentUserId;
    if (uid == null) throw StateError('User must be signed in');

    final postRef = _posts.doc(postId);
    final postSnap = await postRef.get();
    if (!postSnap.exists || postSnap.data() == null) return;

    final authorId = postSnap.data()!['authorId'] as String?;
    if (authorId != uid) {
      throw StateError('Only the author can delete this post');
    }

    final commentsRef = _comments(postId);
    final commentsSnap = await commentsRef.get();

    final batch = _firestore.batch();
    for (final doc in commentsSnap.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(postRef);
    await batch.commit();
  }

  /// Deletes the current user's comment and decrements post commentCount.
  Future<void> deleteComment(String postId) async {
    final uid = AuthService.instance.currentUserId;
    if (uid == null) throw StateError('User must be signed in');

    final ref = _comments(postId).doc(uid);
    final existing = await ref.get();
    if (!existing.exists) return;

    final postRef = _posts.doc(postId);
    await _firestore.runTransaction((tx) async {
      tx.delete(ref);
      tx.update(postRef, {'commentCount': FieldValue.increment(-1)});
    });
  }
}
