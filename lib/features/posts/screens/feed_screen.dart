import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_strings.dart';
import '../../../core/constants/route_paths.dart';
import '../../../features/auth/auth_service.dart';
import '../models/post.dart';
import '../posts_service.dart';

/// Main feed of posts.
class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.navFeed),
        leading: IconButton(
          icon: const Icon(Icons.person),
          onPressed: () => context.push(RoutePaths.settings),
          tooltip: AppStrings.navSettings,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService.instance.signOut(),
            tooltip: AppStrings.buttonSignOut,
          ),
        ],
      ),
      body: StreamBuilder<List<Post>>(
        stream: PostsService.instance.streamPosts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                AppStrings.errorGeneric,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final posts = snapshot.data!;
          if (posts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  AppStrings.emptyFeed,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 16,
                ),
                itemCount: posts.length,
                itemBuilder: (context, index) => _PostTile(post: posts[index]),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RoutePaths.createPost),
        icon: const Icon(Icons.add),
        label: Text(AppStrings.navNewPost),
      ),
    );
  }
}

class _PostTile extends StatelessWidget {
  const _PostTile({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final displayTitle = post.title?.isNotEmpty == true
        ? post.title
        : post.link ?? post.content ?? AppStrings.contentItemLabel;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
      child: ListTile(
        title: Text(
          displayTitle!,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (post.content != null && post.content!.isNotEmpty)
              Text(
                post.content!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                text: '— ',
                style: Theme.of(context).textTheme.bodySmall,
                children: [
                  TextSpan(
                    text: post.authorDisplayName ?? AppStrings.anonymous,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const TextSpan(text: ' —'),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (AuthService.instance.currentUserId != null) ...[
                  _buildVoteIndicator(
                    context,
                    upvoted: post.upvotedBy.contains(AuthService.instance.currentUserId),
                    downvoted: post.downvotedBy.contains(AuthService.instance.currentUserId),
                  ),
                  const SizedBox(width: 8),
                ],
                Icon(
                  Icons.arrow_upward,
                  size: 14,
                  color: Colors.green.shade700,
                ),
                const SizedBox(width: 2),
                Text('${post.score}'),
                const SizedBox(width: 16),
                Icon(Icons.comment_outlined, size: 14),
                const SizedBox(width: 2),
                Text('${post.commentCount}'),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(RoutePaths.postDetailById(post.id)),
      ),
    );
  }

  Widget _buildVoteIndicator(BuildContext context, {required bool upvoted, required bool downvoted}) {
    final color = Theme.of(context).colorScheme.primary;
    if (upvoted) {
      return RotatedBox(
        quarterTurns: 1,
        child: Text('= )', style: TextStyle(fontSize: 12, color: color)),
      );
    }
    if (downvoted) {
      return RotatedBox(
        quarterTurns: 1,
        child: Text('= (', style: TextStyle(fontSize: 12, color: color)),
      );
    }
    return const SizedBox.shrink();
  }
}
