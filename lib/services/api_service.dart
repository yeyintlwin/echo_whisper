import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../config/api_config.dart';

/// API service for handling HTTP requests to the backend
class ApiService {
  /// Fetch posts with pagination
  static Future<ApiResponse<List<Post>>> fetchPosts({
    int limit = 10,
    int offset = 0,
  }) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/posts').replace(
        queryParameters: {
          'limit': limit.toString(),
          'offset': offset.toString(),
        },
      );

      debugPrint('Fetching posts from: $uri');

      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic jsonData = json.decode(response.body);

        // Handle different possible response formats
        List<dynamic> postsJson;
        if (jsonData is Map<String, dynamic>) {
          if (jsonData.containsKey('posts')) {
            postsJson = jsonData['posts'];
          } else if (jsonData.containsKey('data')) {
            postsJson = jsonData['data'];
          } else {
            postsJson = [jsonData];
          }
        } else if (jsonData is List) {
          postsJson = jsonData;
        } else {
          postsJson = [];
        }

        final posts = postsJson
            .map((postJson) {
              try {
                return Post.fromApiJson(postJson as Map<String, dynamic>);
              } catch (e) {
                debugPrint('Error parsing post: $e');
                return null;
              }
            })
            .where((post) => post != null)
            .cast<Post>()
            .toList();

        return ApiResponse<List<Post>>(
          data: posts,
          success: true,
          message: 'Posts fetched successfully',
        );
      } else {
        return ApiResponse<List<Post>>(
          data: [],
          success: false,
          message: 'Failed to fetch posts: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('Error fetching posts: $e');
      return ApiResponse<List<Post>>(
        data: [],
        success: false,
        message: 'Network error: $e',
      );
    }
  }

  /// Delete a post
  static Future<ApiResponse<bool>> deletePost(String postId) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/posts/$postId');

      debugPrint('Deleting post: $uri');

      final response = await http.delete(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      debugPrint('Delete response status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        return ApiResponse<bool>(
          data: true,
          success: true,
          message: 'Post deleted successfully',
        );
      } else {
        return ApiResponse<bool>(
          data: false,
          success: false,
          message: 'Failed to delete post: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('Error deleting post: $e');
      return ApiResponse<bool>(
        data: false,
        success: false,
        message: 'Network error: $e',
      );
    }
  }
}

/// Generic API response wrapper
class ApiResponse<T> {
  final T data;
  final bool success;
  final String message;

  ApiResponse({
    required this.data,
    required this.success,
    required this.message,
  });
}
