# EchoWhisper API Specification

## Project Overview

**EchoWhisper** is a simplified social media application with the following key characteristics:

- **No traditional authentication** - Users are automatically created using device ID + date
- **Text-only content** - No media uploads, only text posts
- **Predefined avatars** - Users select from available avatar options
- **Community moderation** - Posts auto-delete after 10+ reports
- **Multi-language support** - English, Japanese, Burmese

### Technology Stack

- **Backend Framework**: Spring Boot (Java)
- **Database**: MySQL
- **Authentication**: Device-based (no passwords)
- **Notifications**: Firebase Cloud Messaging
- **API Style**: RESTful JSON

---

## Database Schema

### Users Table

```sql
CREATE TABLE users (
    id VARCHAR(255) PRIMARY KEY,           -- device_id + date format
    device_id VARCHAR(255) NOT NULL,       -- Unique device identifier
    display_name VARCHAR(40) NOT NULL,     -- User's chosen name
    avatar_id INT NOT NULL,                -- Reference to predefined avatar
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (avatar_id) REFERENCES avatars(id)
);
```

### Posts Table

```sql
CREATE TABLE posts (
    id VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    author_id VARCHAR(255) NOT NULL,
    title VARCHAR(200) NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    report_count INTEGER DEFAULT 0,
    FOREIGN KEY (author_id) REFERENCES users(id)
);
```

### Comments Table

```sql
CREATE TABLE comments (
    id VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    post_id VARCHAR(36) NOT NULL,
    author_id VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    parent_comment_id VARCHAR(36) NULL, -- For replies
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (post_id) REFERENCES posts(id),
    FOREIGN KEY (author_id) REFERENCES users(id),
    FOREIGN KEY (parent_comment_id) REFERENCES comments(id)
);
```

### Reactions Table

```sql
CREATE TABLE reactions (
    id VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    post_id VARCHAR(36) NOT NULL,
    user_id VARCHAR(255) NOT NULL,
    reaction_type VARCHAR(20) NOT NULL, -- 'like', 'love', 'laugh', etc.
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    UNIQUE KEY unique_reaction (post_id, user_id, reaction_type)
);
```

### Reports Table

```sql
CREATE TABLE reports (
    id VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    post_id VARCHAR(36) NOT NULL,
    reporter_id VARCHAR(255) NOT NULL,
    reason VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(id),
    FOREIGN KEY (reporter_id) REFERENCES users(id),
    UNIQUE KEY unique_report (post_id, reporter_id) -- One report per user per post
);
```

### User_Blocks Table

```sql
CREATE TABLE user_blocks (
    id VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    blocker_id VARCHAR(255) NOT NULL,
    blocked_id VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (blocker_id) REFERENCES users(id),
    FOREIGN KEY (blocked_id) REFERENCES users(id),
    UNIQUE KEY unique_block (blocker_id, blocked_id)
);
```

### Notifications Table

```sql
CREATE TABLE notifications (
    id VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    user_id VARCHAR(255) NOT NULL,
    type VARCHAR(50) NOT NULL, -- 'like', 'comment', 'follow'
    title VARCHAR(200) NOT NULL,
    subtitle TEXT,
    actor_id VARCHAR(255) NOT NULL,
    target_id VARCHAR(36), -- Post ID or Comment ID
    target_type VARCHAR(20), -- 'post' or 'comment'
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (actor_id) REFERENCES users(id)
);
```

### Avatars Table

```sql
CREATE TABLE avatars (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE
);
```

---

## Authentication System

### Device-Based Authentication

- **No passwords or emails required**
- User ID format: `{device_id}_{YYYY-MM-DD}`
- Device ID is sent in request headers
- No JWT tokens - use device ID for identification

### Request Headers

```
X-Device-ID: {unique_device_identifier}
Content-Type: application/json
```

### User Creation Logic

```java
// Pseudo-code for user creation
String deviceId = request.getHeader("X-Device-ID");
String date = LocalDate.now().toString();
String userId = deviceId + "_" + date;

// Check if user exists, if not create
User user = userRepository.findByDeviceIdAndDate(deviceId, date);
if (user == null) {
    user = new User();
    user.setId(userId);
    user.setDeviceId(deviceId);
    user.setDisplayName("User_" + deviceId.substring(0, 8));
    user.setAvatarId(1); // Default avatar
    userRepository.save(user);
}
```

---

## API Endpoints

### 1. User Management

#### Create/Get User

```http
POST /api/v1/users/me
Headers: X-Device-ID: {device_id}
```

**Request Body:**

```json
{
  "display_name": "John Doe",
  "avatar_id": 3
}
```

**Response:**

```json
{
  "success": true,
  "data": {
    "id": "device123_2024-01-15",
    "device_id": "device123",
    "display_name": "John Doe",
    "avatar_id": 3,
    "created_at": "2024-01-15T10:30:00Z",
    "updated_at": "2024-01-15T10:30:00Z"
  }
}
```

#### Update User Profile

```http
PUT /api/v1/users/me
Headers: X-Device-ID: {device_id}
```

**Request Body:**

```json
{
  "display_name": "New Name",
  "avatar_id": 5
}
```

#### Get Available Avatars

```http
GET /api/v1/avatars
```

**Response:**

```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Default Avatar",
      "image_url": "https://api.echowhisper.com/avatars/1.png"
    },
    {
      "id": 2,
      "name": "Smiley Face",
      "image_url": "https://api.echowhisper.com/avatars/2.png"
    }
  ]
}
```

### 2. Posts Management

#### Create Post

```http
POST /api/v1/posts
Headers: X-Device-ID: {device_id}
```

**Request Body:**

```json
{
  "title": "My First Post",
  "content": "This is the content of my post. It can be multiple lines of text."
}
```

**Response:**

```json
{
  "success": true,
  "data": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "author_id": "device123_2024-01-15",
    "title": "My First Post",
    "content": "This is the content of my post...",
    "created_at": "2024-01-15T10:30:00Z",
    "updated_at": "2024-01-15T10:30:00Z",
    "likes_count": 0,
    "comments_count": 0,
    "is_liked": false
  }
}
```

#### Get Feed Posts

```http
GET /api/v1/posts/feed?page=1&limit=20
Headers: X-Device-ID: {device_id}
```

**Response:**

```json
{
  "success": true,
  "data": {
    "posts": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440000",
        "author_id": "device123_2024-01-15",
        "author_display_name": "John Doe",
        "author_avatar_id": 3,
        "title": "My First Post",
        "content": "This is the content...",
        "created_at": "2024-01-15T10:30:00Z",
        "likes_count": 5,
        "comments_count": 2,
        "is_liked": true
      }
    ],
    "pagination": {
      "current_page": 1,
      "total_pages": 10,
      "total_items": 200,
      "items_per_page": 20
    }
  }
}
```

#### Like/Unlike Post

```http
POST /api/v1/posts/{post_id}/like
Headers: X-Device-ID: {device_id}
```

#### Report Post

```http
POST /api/v1/posts/{post_id}/report
Headers: X-Device-ID: {device_id}
```

**Request Body:**

```json
{
  "reason": "inappropriate_content",
  "description": "This post contains offensive language"
}
```

### 3. Comments Management

#### Create Comment

```http
POST /api/v1/posts/{post_id}/comments
Headers: X-Device-ID: {device_id}
```

**Request Body:**

```json
{
  "content": "Great post! I agree with your point.",
  "parent_comment_id": null
}
```

#### Get Post Comments

```http
GET /api/v1/posts/{post_id}/comments?page=1&limit=20
Headers: X-Device-ID: {device_id}
```

### 4. User Interactions

#### Block User

```http
POST /api/v1/users/{user_id}/block
Headers: X-Device-ID: {device_id}
```

#### Unblock User

```http
DELETE /api/v1/users/{user_id}/block
Headers: X-Device-ID: {device_id}
```

#### Get Blocked Users

```http
GET /api/v1/users/blocked
Headers: X-Device-ID: {device_id}
```

### 5. Notifications

#### Get Notifications

```http
GET /api/v1/notifications?page=1&limit=20
Headers: X-Device-ID: {device_id}
```

**Response:**

```json
{
  "success": true,
  "data": {
    "notifications": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440000",
        "type": "like",
        "title": "John Doe liked your post",
        "subtitle": "My First Post",
        "actor_id": "device456_2024-01-15",
        "actor_display_name": "Jane Smith",
        "actor_avatar_id": 2,
        "target_id": "550e8400-e29b-41d4-a716-446655440001",
        "target_type": "post",
        "is_read": false,
        "created_at": "2024-01-15T11:00:00Z"
      }
    ],
    "unread_count": 5
  }
}
```

#### Mark Notification as Read

```http
PUT /api/v1/notifications/{notification_id}/read
Headers: X-Device-ID: {device_id}
```

---

## Request/Response Format

### Standard Response Structure

```json
{
  "success": true,
  "data": { /* actual data */ },
  "message": "Operation completed successfully",
  "timestamp": "2024-01-15T10:30:00Z"
}
```

### Error Response Structure

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Display name must be between 1 and 40 characters",
    "details": {
      "field": "display_name",
      "value": "This name is way too long and exceeds the maximum allowed length"
    }
  },
  "timestamp": "2024-01-15T10:30:00Z"
}
```

---

## Error Handling

### HTTP Status Codes

- **200 OK** - Successful request
- **201 Created** - Resource created successfully
- **400 Bad Request** - Invalid request data
- **401 Unauthorized** - Missing or invalid device ID
- **403 Forbidden** - User blocked or insufficient permissions
- **404 Not Found** - Resource not found
- **409 Conflict** - Resource already exists
- **422 Unprocessable Entity** - Validation errors
- **500 Internal Server Error** - Server error

### Error Codes

- **VALIDATION_ERROR** - Input validation failed
- **USER_NOT_FOUND** - User doesn't exist
- **POST_NOT_FOUND** - Post doesn't exist
- **ALREADY_LIKED** - User already liked the post
- **ALREADY_BLOCKED** - User already blocked
- **CONTENT_TOO_LONG** - Content exceeds limits
- **INVALID_AVATAR** - Avatar ID doesn't exist

---

## Special Rules & Business Logic

### 1. Automatic Post Deletion

```java
// When a post receives 10+ reports, automatically delete it
@EventListener
public void handlePostReport(PostReportedEvent event) {
    Post post = event.getPost();
    if (post.getReportCount() >= 10) {
        post.setDeleted(true);
        postRepository.save(post);
        
        // Send notification to post author
        notificationService.notifyPostDeleted(post.getAuthorId(), post.getId());
    }
}
```

### 2. Feed Filtering

- Exclude posts from blocked users
- Exclude deleted posts
- Order by creation date (newest first)
- Include author information with each post

### 3. User ID Generation

```java
public String generateUserId(String deviceId) {
    String date = LocalDate.now().toString(); // YYYY-MM-DD
    return deviceId + "_" + date;
}
```

### 4. Content Validation

- **Display Name**: 1-40 characters, no special characters
- **Post Title**: 1-200 characters
- **Post Content**: 1-5000 characters
- **Comment Content**: 1-1000 characters

### 5. Notification Triggers

- **Like**: When someone likes your post
- **Comment**: When someone comments on your post
- **Reply**: When someone replies to your comment
- **Post Deleted**: When your post is auto-deleted due to reports

---

## Database Constraints & Indexes

### Indexes

```sql
-- Performance indexes
CREATE INDEX idx_posts_author_created ON posts(author_id, created_at);
CREATE INDEX idx_comments_post_created ON comments(post_id, created_at);
CREATE INDEX idx_reactions_post_user ON reactions(post_id, user_id);
CREATE INDEX idx_reports_post ON reports(post_id);
CREATE INDEX idx_notifications_user_created ON notifications(user_id, created_at);
CREATE INDEX idx_user_blocks_blocker ON user_blocks(blocker_id);
CREATE INDEX idx_users_device_id ON users(device_id);
```

### Constraints

- Unique constraint on (post_id, user_id, reaction_type) in reactions table
- Unique constraint on (post_id, reporter_id) in reports table
- Unique constraint on (blocker_id, blocked_id) in user_blocks table
- Foreign key constraints on all reference fields

---

## Implementation Notes

### 1. Spring Boot Configuration

- Use Spring Data JPA for database operations
- Configure MySQL database connection with proper connection pooling
- Implement pagination for all list endpoints
- Add request/response logging
- Configure CORS for mobile app

#### MySQL Configuration Example

```properties
# application.properties
spring.datasource.url=jdbc:mysql://localhost:3306/echowhisper?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true
spring.datasource.username=your_username
spring.datasource.password=your_password
spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver

# JPA Configuration
spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=false
spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.MySQL8Dialect
spring.jpa.properties.hibernate.format_sql=true

# Connection Pool
spring.datasource.hikari.maximum-pool-size=20
spring.datasource.hikari.minimum-idle=5
spring.datasource.hikari.idle-timeout=300000
spring.datasource.hikari.connection-timeout=20000
```

### 2. Security Considerations

- Validate device ID format
- Rate limiting per device ID
- Input sanitization for all text fields
- SQL injection prevention

### 3. Performance Optimizations

- Use database indexes for frequent queries
- Implement caching for avatar data
- Batch notification processing
- Connection pooling for database

### 4. Monitoring & Logging

- Log all API requests/responses
- Monitor database performance
- Track error rates and response times
- Alert on high report counts

---

## Testing Requirements

### Unit Tests

- Test all service layer methods
- Test data validation logic
- Test business rules (auto-deletion, blocking)

### Integration Tests

- Test complete API endpoints
- Test database operations
- Test error scenarios

### Performance Tests

- Test with large datasets
- Test concurrent requests
- Test database query performance

---

*This specification should be used as a complete guide for implementing the EchoWhisper API backend. All endpoints, data structures, and business rules are defined here.*
