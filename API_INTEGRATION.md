# API Integration Guide

This document describes how the Echo Whisper app has been updated to fetch data from an API instead of local JSON files.

## Changes Made

### 1. Added HTTP Package

- Added `http: ^1.1.0` to `pubspec.yaml` for making HTTP requests

### 2. Created API Service (`lib/services/api_service.dart`)

- `ApiService.fetchPosts()` - Fetches posts with pagination support
- `ApiService.deletePost()` - Deletes a post via API
- Handles different API response formats
- Includes error handling and logging

### 3. Updated Post Model (`lib/models/post.dart`)

- Added `Post.fromApiJson()` factory constructor
- Handles both snake_case and camelCase API response formats
- Supports different field name variations

### 4. Updated Home Screen (`lib/screens/home_screen.dart`)

- Replaced JSON data loading with API calls
- Implemented offset-based pagination
- Added loading indicators for initial load and pagination
- Added error handling with user feedback
- Maintains existing UI design and functionality

### 5. Created API Configuration (`lib/config/api_config.dart`)

- Centralized API configuration
- Easy to change base URL and other settings

## API Endpoint

The app expects the following API endpoint:

```
GET http://localhost:8080/api/posts?limit=10&offset=0
```

### Expected Response Format

The API can return data in any of these formats. The `author_display_name` field is optional - if not provided, the app will fall back to using `author_username`.

#### Format 1: Wrapped in "posts" key

```json
{
  "posts": [
    {
      "id": "1",
      "content": "Post content",
      "author_id": 1,
      "author_username": "username",
      "author_display_name": "Display Name",
      "author_avatar_url": "https://example.com/avatar.jpg",
      "created_at": "2024-01-01T12:00:00.000Z",
      "updated_at": "2024-01-01T12:00:00.000Z",
      "likes_count": 5,
      "comments_count": 2
    }
  ]
}
```

#### Format 2: Wrapped in "data" key

```json
{
  "data": [
    {
      "id": "1",
      "content": "Post content",
      "authorId": 1,
      "authorUsername": "username",
      "authorDisplayName": "Display Name",
      "authorAvatarUrl": "https://example.com/avatar.jpg",
      "createdAt": "2024-01-01T12:00:00.000Z",
      "updatedAt": "2024-01-01T12:00:00.000Z",
      "likesCount": 5,
      "commentsCount": 2
    }
  ]
}
```

#### Format 3: Direct array

```json
[
  {
    "id": "1",
    "content": "Post content",
    "author_id": 1,
    "author_username": "username",
    "author_display_name": "Display Name",
    "author_avatar_url": "https://example.com/avatar.jpg",
    "created_at": "2024-01-01T12:00:00.000Z",
    "updated_at": "2024-01-01T12:00:00.000Z",
    "likes_count": 5,
    "comments_count": 2
  }
]
```

## Pagination

The app implements offset-based pagination:

- `limit`: Number of posts to fetch (default: 10)
- `offset`: Number of posts to skip (starts at 0)

### Pagination Logic

1. Initial load: `offset=0, limit=10`
2. Load more: `offset=10, limit=10`
3. Load more: `offset=20, limit=10`
4. And so on...

The app automatically loads more posts when the user scrolls to the bottom.

## Configuration

To change the API endpoint, update `lib/config/api_config.dart`:

```dart
class ApiConfig {
  static const String baseUrl = 'http://your-server.com/api';
  static const int defaultPostsPerPage = 10;
  // ... other settings
}
```

## Error Handling

The app includes comprehensive error handling:

- Network errors
- API errors (non-200 status codes)
- JSON parsing errors
- User feedback via SnackBar messages

## Testing

To test the integration:

1. Start your API server on `http://localhost:8080`
2. Ensure the `/api/posts` endpoint returns data in one of the supported formats
3. Run the Flutter app
4. The home screen should load posts from the API
5. Scroll down to test pagination
6. Pull to refresh to test refresh functionality

## Fallback

If the API is not available, the app will show error messages. You can implement a fallback to local JSON data by modifying the `_loadPosts()` method in `HomeScreen`.

## Database Integration

The API should return data that matches your database schema. Use the SQL queries from `database/queries.sql` to test your API endpoints:

```sql
-- Test the posts_with_authors view
SELECT * FROM posts_with_authors ORDER BY created_at DESC LIMIT 10;
```

This will give you the exact format your API should return.
