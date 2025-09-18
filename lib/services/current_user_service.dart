import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/user.dart';

/// Service to manage the current user's data
/// This ensures consistent user data across the entire app
class CurrentUserService {
  static const int _currentUserId = 1;
  static User? _currentUser;
  static bool _isInitialized = false;

  /// Initialize the current user from JSON
  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final String jsonString = await rootBundle.loadString(
        'lib/data/current_user.json',
      );
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final Map<String, dynamic> userJson = jsonData['currentUser'];

      _currentUser = User.fromJson(userJson);
      _isInitialized = true;
    } catch (e) {
      debugPrint('Error loading current user from JSON: $e');
      // Fallback to basic user data if JSON loading fails
      _currentUser = User(
        id: _currentUserId,
        username: 'Alice',
        email: 'alice@example.com',
        displayName: 'Alice',
        avatarUrl:
            'https://ui-avatars.com/api/?name=Alice&background=9C27B0&color=fff&size=100',
        bio: 'Flutter developer and coffee enthusiast ☕',
        postsCount: 42,
        createdAt: DateTime.now().subtract(const Duration(days: 365)),
        updatedAt: DateTime.now(),
      );
      _isInitialized = true;
    }
  }

  /// Get the current user's ID
  static int get currentUserId => _currentUserId;

  /// Get the current user's data
  static User get currentUser {
    if (!_isInitialized || _currentUser == null) {
      throw Exception(
        'CurrentUserService not initialized. Call CurrentUserService.initialize() first.',
      );
    }
    return _currentUser!;
  }

  /// Get the current user's display name (with fallback to username)
  static String get currentUserDisplayName =>
      currentUser.displayName ?? currentUser.username;

  /// Get the current user's username
  static String get currentUserUsername => currentUser.username;

  /// Get the current user's avatar URL
  static String get currentUserAvatarUrl => currentUser.avatarUrl ?? '';

  /// Check if a given user ID is the current user
  static bool isCurrentUser(int userId) => userId == _currentUserId;

  /// Update current user data (for future API integration)
  static void updateCurrentUser(User updatedUser) {
    _currentUser = updatedUser;
  }

  /// Update current user's avatar URL
  static void updateAvatarUrl(String newAvatarUrl) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        avatarUrl: newAvatarUrl,
        updatedAt: DateTime.now(),
      );
    }
  }

  /// Update current user's display name
  static void updateDisplayName(String newDisplayName) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        displayName: newDisplayName,
        updatedAt: DateTime.now(),
      );
    }
  }

  /// Update current user's bio
  static void updateBio(String newBio) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        bio: newBio,
        updatedAt: DateTime.now(),
      );
    }
  }
}
