import '../models/user.dart';

/// Standalone user data service that maintains all user information
/// This service provides a single source of truth for all user data
class UserDataService {
  static final Map<int, User> _users = {};
  static bool _isInitialized = false;

  /// Initialize the user data service (now handled by DataService)
  static void initialize() {
    if (_isInitialized) return;
    _isInitialized = true;
  }

  /// Get all users
  static Map<int, User> getAllUsers() {
    if (!_isInitialized) initialize();
    return Map.from(_users);
  }

  /// Get a specific user by ID
  static User? getUserById(int userId) {
    if (!_isInitialized) initialize();
    return _users[userId];
  }

  /// Get user by username
  static User? getUserByUsername(String username) {
    if (!_isInitialized) initialize();
    return _users.values.firstWhere(
      (user) => user.username == username,
      orElse: () => throw Exception('User not found'),
    );
  }

  /// Add a new user
  static void addUser(User user) {
    _users[user.id] = user;
  }

  /// Update an existing user
  static void updateUser(User user) {
    if (_users.containsKey(user.id)) {
      _users[user.id] = user;
    }
  }

  /// Get all user IDs
  static List<int> getAllUserIds() {
    if (!_isInitialized) initialize();
    return _users.keys.toList();
  }

  /// Get all usernames
  static List<String> getAllUsernames() {
    if (!_isInitialized) initialize();
    return _users.values.map((user) => user.username).toList();
  }

  /// Check if user exists
  static bool userExists(int userId) {
    if (!_isInitialized) initialize();
    return _users.containsKey(userId);
  }
}
