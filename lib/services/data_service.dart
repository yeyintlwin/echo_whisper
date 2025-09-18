import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/post.dart';
import '../models/comment.dart';
import '../models/app_notification.dart';
import '../models/user.dart';
import 'user_data_service.dart';
import 'current_user_service.dart';

/// Unified data service that provides all app data
/// This service can be easily replaced with API calls in the future
class DataService {
  // Private data storage
  static final List<Post> _posts = [];
  static final List<Comment> _comments = [];
  static final List<AppNotification> _notifications = [];
  static bool _isInitialized = false;

  /// Initialize the data service with JSON data
  static Future<void> initialize() async {
    if (_isInitialized) return;

    // Initialize current user service first
    await CurrentUserService.initialize();

    // Load data from JSON files
    await _loadUsersFromJson();
    await _loadPostsFromJson();
    await _loadCommentsFromJson();
    await _loadNotificationsFromJson();

    _isInitialized = true;
  }

  /// Get all posts
  static List<Post> getPosts() {
    if (!_isInitialized) {
      throw Exception(
        'DataService not initialized. Call DataService.initialize() first.',
      );
    }
    return List.from(_posts);
  }

  /// Get all comments
  static List<Comment> getComments() {
    if (!_isInitialized) {
      throw Exception(
        'DataService not initialized. Call DataService.initialize() first.',
      );
    }
    return List.from(_comments);
  }

  /// Get all notifications
  static List<AppNotification> getNotifications() {
    if (!_isInitialized) {
      throw Exception(
        'DataService not initialized. Call DataService.initialize() first.',
      );
    }
    return List.from(_notifications);
  }

  /// Get all users
  static Map<int, User> getAllUsers() {
    if (!_isInitialized) initialize();
    return UserDataService.getAllUsers();
  }

  /// Get a specific user by ID
  static User? getUserById(int userId) {
    if (!_isInitialized) initialize();
    return UserDataService.getUserById(userId);
  }

  /// Get posts by user ID
  static List<Post> getPostsByUser(int userId) {
    return getPosts().where((post) => post.authorId == userId).toList();
  }

  /// Get comments for a specific post
  static List<Comment> getCommentsForPost(String postId) {
    return getComments().where((comment) => comment.postId == postId).toList();
  }

  /// Get unread notifications
  static List<AppNotification> getUnreadNotifications() {
    return getNotifications()
        .where((notification) => !notification.isRead)
        .toList();
  }

  /// Add a new post
  static void addPost(Post post) {
    _posts.add(post);
  }

  /// Delete a post
  static void deletePost(String postId) {
    _posts.removeWhere((post) => post.id == postId);
    // Also remove related comments and notifications
    _comments.removeWhere((comment) => comment.postId == postId);
    _notifications.removeWhere(
      (notification) =>
          notification.targetId == postId && notification.targetType == 'post',
    );
  }

  /// Add a new comment
  static void addComment(Comment comment) {
    _comments.add(comment);
  }

  /// Add a new notification
  static void addNotification(AppNotification notification) {
    _notifications.add(notification);
  }

  /// Mark notification as read
  static void markNotificationAsRead(String notificationId) {
    final notification = _notifications.firstWhere(
      (n) => n.id == notificationId,
      orElse: () => throw Exception('Notification not found'),
    );
    final index = _notifications.indexOf(notification);
    _notifications[index] = notification.copyWith(isRead: true);
  }

  /// Mark all notifications as read
  static void markAllNotificationsAsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
  }

  // Private JSON loading methods
  static Future<void> _loadUsersFromJson() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'lib/data/users.json',
      );
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List<dynamic> usersJson = jsonData['users'];

      // Initialize UserDataService first
      UserDataService.initialize();

      for (final userJson in usersJson) {
        final user = User.fromJson(userJson);
        UserDataService.addUser(user);
      }

      debugPrint('Loaded ${usersJson.length} users from JSON');
    } catch (e) {
      debugPrint('Error loading users from JSON: $e');
      // No fallback - JSON loading is required
      rethrow;
    }
  }

  static Future<void> _loadPostsFromJson() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'lib/data/posts.json',
      );
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List<dynamic> postsJson = jsonData['posts'];

      for (final postJson in postsJson) {
        // Get user data for the post author
        final user = UserDataService.getUserById(postJson['authorId']);
        if (user != null) {
          final post = Post(
            id: postJson['id'],
            title: postJson['title'],
            content: postJson['content'],
            authorId: postJson['authorId'],
            authorUsername: user.username,
            authorAvatarUrl: user.avatarUrl,
            createdAt: DateTime.parse(postJson['createdAt']),
            updatedAt: DateTime.parse(postJson['updatedAt']),
            likesCount: postJson['likesCount'],
            commentsCount: postJson['commentsCount'],
          );
          _posts.add(post);
        } else {
          debugPrint(
            'Warning: User not found for post ${postJson['id']} with authorId ${postJson['authorId']}',
          );
        }
      }

      debugPrint('Loaded ${_posts.length} posts from JSON');
    } catch (e) {
      debugPrint('Error loading posts from JSON: $e');
    }
  }

  static Future<void> _loadCommentsFromJson() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'lib/data/comments.json',
      );
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List<dynamic> commentsJson = jsonData['comments'];

      for (final commentJson in commentsJson) {
        // Get user data for the comment author
        final user = UserDataService.getUserById(commentJson['authorId']);
        if (user != null) {
          final comment = Comment(
            id: commentJson['id'],
            postId: commentJson['postId'],
            authorId: commentJson['authorId'],
            authorUsername: user.username,
            authorAvatarUrl: user.avatarUrl,
            content: commentJson['content'],
            createdAt: DateTime.parse(commentJson['createdAt']),
            updatedAt: DateTime.parse(commentJson['updatedAt']),
          );
          _comments.add(comment);
        } else {
          debugPrint(
            'Warning: User not found for comment ${commentJson['id']} with authorId ${commentJson['authorId']}',
          );
        }
      }

      debugPrint('Loaded ${_comments.length} comments from JSON');
    } catch (e) {
      debugPrint('Error loading comments from JSON: $e');
    }
  }

  static Future<void> _loadNotificationsFromJson() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'lib/data/notifications.json',
      );
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List<dynamic> notificationsJson = jsonData['notifications'];

      for (final notificationJson in notificationsJson) {
        // Get user data for the notification actor
        final user = UserDataService.getUserById(notificationJson['actorId']);
        if (user != null) {
          final notification = AppNotification(
            id: notificationJson['id'],
            type: NotificationType.values.firstWhere(
              (type) =>
                  type.toString().split('.').last == notificationJson['type'],
              orElse: () => NotificationType.like,
            ),
            title: notificationJson['title'],
            subtitle: notificationJson['subtitle'],
            actorId: notificationJson['actorId'],
            actorUsername: user.username,
            actorAvatarUrl: user.avatarUrl,
            targetId: notificationJson['targetId'],
            targetType: notificationJson['targetType'],
            createdAt: DateTime.parse(notificationJson['createdAt']),
            isRead: notificationJson['isRead'],
          );
          _notifications.add(notification);
        } else {
          debugPrint(
            'Warning: User not found for notification ${notificationJson['id']} with actorId ${notificationJson['actorId']}',
          );
        }
      }

      debugPrint('Loaded ${_notifications.length} notifications from JSON');
    } catch (e) {
      debugPrint('Error loading notifications from JSON: $e');
    }
  }
}
