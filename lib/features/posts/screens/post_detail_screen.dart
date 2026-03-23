import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_strings.dart';
import '../../../core/constants/route_paths.dart';
import '../../../features/auth/auth_service.dart';
import '../models/comment.dart';
import '../models/post.dart';
import '../posts_service.dart';

/// Post detail with voting and comments (one per user).
class PostDetailScreen extends StatelessWidget {
  const PostDetailScreen({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Post?>(
      stream: PostsService.instance.streamPost(postId),
      builder: (context, postSnapshot) {
        if (!postSnapshot.hasData) {
          return Scaffold(
            appBar: AppBar(
              title: Text(AppStrings.contentItemLabel),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go(RoutePaths.feed),
              ),
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final post = postSnapshot.data;
        if (post == null) {
          return Scaffold(
            appBar: AppBar(
              title: Text(AppStrings.contentItemLabel),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go(RoutePaths.feed),
              ),
            ),
            body: Center(child: Text(AppStrings.errorGeneric)),
          );
        }
        final appBarTitle = post.title?.isNotEmpty == true
            ? post.title!
            : (post.link ?? post.content ?? AppStrings.contentItemLabel);
        final isAuthor = AuthService.instance.currentUserId == post.authorId;
        return Scaffold(
          appBar: AppBar(
            title: Text(appBarTitle),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go(RoutePaths.feed),
            ),
            actions: [
              if (isAuthor)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    if (value == 'delete') {
                      _showDeleteConfirmDialog(context, post.id);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline,
                              color: Theme.of(context).colorScheme.error),
                          const SizedBox(width: 8),
                          Text(AppStrings.buttonDelete),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          body: _PostDetailContent(post: post),
        );
      },
    );
  }

  void _showDeleteConfirmDialog(BuildContext context, String postId) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.postDeleteConfirmTitle),
        content: Text(AppStrings.postDeleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(AppStrings.buttonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              try {
                await PostsService.instance.deletePost(postId);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppStrings.postDeleted)),
                  );
                  context.go(RoutePaths.feed);
                }
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppStrings.errorGeneric)),
                  );
                }
              }
            },
            child: Text(AppStrings.buttonDelete),
          ),
        ],
      ),
    );
  }
}

class _PostDetailContent extends StatefulWidget {
  const _PostDetailContent({required this.post});

  final Post post;

  @override
  State<_PostDetailContent> createState() => _PostDetailContentState();
}

class _PostDetailContentState extends State<_PostDetailContent> {
  late Post _post;

  @override
  void initState() {
    super.initState();
    _post = widget.post;
  }

  Future<void> _showCommentDialog(BuildContext context, String postId) async {
    final existing = await PostsService.instance.getUserComment(postId);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => _CommentDialog(
        postId: postId,
        initialBody: existing?.body ?? '',
      ),
    );
  }

  @override
  void didUpdateWidget(covariant _PostDetailContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.post.id != oldWidget.post.id) {
      _post = widget.post;
    }
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Post?>(
      stream: PostsService.instance.streamPost(widget.post.id),
      builder: (context, postSnap) {
        if (postSnap.hasData && postSnap.data != null) {
          _post = postSnap.data!;
        }
        return Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text.rich(
                      TextSpan(
                        text: '— ',
                        style: Theme.of(context).textTheme.bodySmall,
                        children: [
                          TextSpan(
                            text: _post.authorDisplayName ?? AppStrings.anonymous,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontStyle: FontStyle.italic),
                          ),
                          const TextSpan(text: ' —'),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  if (_post.content != null && _post.content!.isNotEmpty) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Text(
                            _post.content!,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (_post.link != null && _post.link!.isNotEmpty) ...[
                    Card(
                      child: InkWell(
                        onTap: () => _openLink(_post.link!),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.link, size: 18),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  _post.link!,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.primary,
                                    decoration: TextDecoration.underline,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _VoteButton(
                            icon: Icons.arrow_upward,
                            isActive: AuthService.instance.currentUserId != null &&
                                _post.upvotedBy.contains(AuthService.instance.currentUserId),
                            onTap: () => PostsService.instance.upvote(_post.id),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text('${_post.score}'),
                          ),
                          _VoteButton(
                            icon: Icons.arrow_downward,
                            isActive: AuthService.instance.currentUserId != null &&
                                _post.downvotedBy.contains(AuthService.instance.currentUserId),
                            onTap: () => PostsService.instance.downvote(_post.id),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Column(
                    children: [
                      Text(
                        AppStrings.commentLabelPlural,
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      FilledButton.tonalIcon(
                        onPressed: () => _showCommentDialog(context, _post.id),
                        icon: const Icon(Icons.add_comment),
                        label: Text(AppStrings.commentAdd),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  StreamBuilder<List<Comment>>(
                stream: PostsService.instance.streamComments(_post.id),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const SizedBox.shrink();
                  }
                  final comments = snap.data!;
                  if (comments.isEmpty) {
                    return Center(
                      child: Text(
                        AppStrings.emptyComments,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  final currentUserId = AuthService.instance.currentUserId;
                  return Column(
                    children: comments
                        .map((c) {
                          final isOwnComment =
                              currentUserId != null && c.authorId == currentUserId;
                          final authorUpvoted = _post.upvotedBy.contains(c.authorId);
                          final authorDownvoted = _post.downvotedBy.contains(c.authorId);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(c.body, textAlign: TextAlign.center),
                              subtitle: Center(
                                child: Text.rich(
                                  TextSpan(
                                    text: '— ',
                                    style: Theme.of(context).textTheme.bodySmall,
                                    children: [
                                      TextSpan(
                                        text: c.authorDisplayName ?? AppStrings.anonymous,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(fontStyle: FontStyle.italic),
                                      ),
                                      TextSpan(text: ' —'),
                                    ],
                                  ),
                                ),
                              ),
                              trailing: (authorUpvoted || authorDownvoted)
                                  ? RotatedBox(
                                      quarterTurns: 1,
                                      child: Text(
                                        authorUpvoted ? '= )' : '= (',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: Theme.of(context).colorScheme.primary,
                                        ),
                                      ),
                                    )
                                  : null,
                              onTap: isOwnComment
                                  ? () => _showCommentDialog(context, _post.id)
                                  : null,
                            ),
                          );
                        })
                        .toList(),
                  );
                },
              ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _VoteButton extends StatelessWidget {
  const _VoteButton({
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, color: isActive ? Theme.of(context).colorScheme.primary : null),
      onPressed: onTap,
    );
  }
}

class _CommentDialog extends StatefulWidget {
  const _CommentDialog({
    required this.postId,
    required this.initialBody,
  });

  final String postId;
  final String initialBody;

  @override
  State<_CommentDialog> createState() => _CommentDialogState();
}

class _CommentDialogState extends State<_CommentDialog> {
  late final TextEditingController _controller;
  bool _isSubmitting = false;
  String? _errorMessage;
  bool _hasExistingComment = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialBody);
    _hasExistingComment = widget.initialBody.isNotEmpty;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await PostsService.instance.deleteComment(widget.postId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppStrings.commentDeleted)),
        );
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = AppStrings.errorGeneric);
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _submit() async {
    final body = _controller.text.trim();
    if (body.isEmpty) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      if (_hasExistingComment) {
        await PostsService.instance.updateComment(widget.postId, body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppStrings.commentAdded)),
          );
        }
      } else {
        await PostsService.instance.addComment(widget.postId, body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppStrings.commentAdded)),
          );
        }
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on StateError catch (_) {
      if (mounted) {
        setState(() => _errorMessage = AppStrings.commentErrorAlreadyExists);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = AppStrings.errorGeneric);
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppStrings.commentAdd),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.commentOnePerUser,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: AppStrings.commentAdd,
              border: const OutlineInputBorder(),
              errorText: _errorMessage,
            ),
            maxLines: 3,
            enabled: !_isSubmitting,
            autofocus: true,
          ),
        ],
      ),
      actions: [
        if (_hasExistingComment)
          TextButton.icon(
            onPressed: _isSubmitting ? null : _delete,
            icon: const Icon(Icons.delete_outline, size: 18),
            label: Text(AppStrings.buttonDelete),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
          ),
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: Text(AppStrings.buttonCancel),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(_hasExistingComment ? AppStrings.buttonSubmit : AppStrings.buttonAdd),
        ),
      ],
    );
  }
}
