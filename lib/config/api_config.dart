/// API configuration for the Echo Whisper app
class ApiConfig {
  /// Base URL for the API
  /// Change this to your actual server URL
  static const String baseUrl = 'http://localhost:8080/api';

  /// Timeout duration for API requests (in seconds)
  static const int timeoutSeconds = 30;

  /// Default number of posts to fetch per page
  static const int defaultPostsPerPage = 10;

  /// Maximum number of posts to fetch per page
  static const int maxPostsPerPage = 50;
}
