import 'package:flutter/material.dart';
import '../models/app_notification.dart';
import '../widgets/slide_up_sheet/post_with_comments_view.dart';
import '../models/post.dart';

class NotificationItemWidget extends StatelessWidget {
  final AppNotification notification;
  const NotificationItemWidget({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72, // Fixed height for all notification items
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: CircleAvatar(
          backgroundImage: notification.actorAvatarUrl != null
              ? NetworkImage(notification.actorAvatarUrl!)
              : null,
          radius: 24,
          child: notification.actorAvatarUrl == null
              ? Text(notification.actorUsername?[0].toUpperCase() ?? '?')
              : null,
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: !notification.isRead
                ? FontWeight.bold
                : FontWeight.normal,
          ),
        ),
        subtitle:
            notification.subtitle != null && notification.subtitle!.isNotEmpty
            ? Text(notification.subtitle!)
            : null,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _formatTime(notification.createdAt),
              style: TextStyle(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
                fontSize: 12,
              ),
            ),
            if (!notification.isRead)
              Container(
                margin: const EdgeInsets.only(top: 4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
        onTap: () {
          // For demonstration, use a sample Post object
          final samplePost = Post(
            id: notification.targetId ?? 'sample_id',
            title: notification.title,
            content:
                notification.subtitle != null &&
                    notification.subtitle!.isNotEmpty
                ? notification.subtitle!
                : notification.title,
            authorId: notification.actorId ?? 0,
            authorUsername: notification.actorUsername ?? 'Unknown User',
            authorAvatarUrl: notification.actorAvatarUrl,
            createdAt: notification.createdAt,
            updatedAt: notification.createdAt,
            likesCount: 42,
            commentsCount: 8,
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Scaffold(
                appBar: AppBar(title: const Text('Post & Comments')),
                body: PostWithCommentsView(post: samplePost),
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'now';
    }
  }
}
