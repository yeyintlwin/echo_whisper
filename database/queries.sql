-- Echo Whisper Database - Useful Queries
-- This file contains commonly used queries for the Echo Whisper app

USE echo_whisper;

-- =============================================
-- USER QUERIES
-- =============================================

-- Get all users ordered by creation date (newest first)
SELECT * FROM users ORDER BY created_at DESC;

-- Get user by username
SELECT * FROM users WHERE username = 'Alice';

-- Search users by display name
SELECT * FROM users WHERE display_name LIKE '%Alice%';

-- Get users created in the last 30 days
SELECT * FROM users WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY);

-- Get user profile with post count
SELECT u.*, COUNT(p.id) as actual_posts_count 
FROM users u 
LEFT JOIN posts p ON u.id = p.author_id 
WHERE u.id = 1 
GROUP BY u.id;

-- =============================================
-- POST QUERIES
-- =============================================

-- Get all posts ordered by creation date (newest first)
SELECT * FROM posts ORDER BY created_at DESC;

-- Get posts by a specific author
SELECT * FROM posts WHERE author_id = 1 ORDER BY created_at DESC;

-- Get most liked posts
SELECT * FROM posts ORDER BY likes_count DESC LIMIT 10;

-- Get posts with most comments
SELECT * FROM posts ORDER BY comments_count DESC LIMIT 10;

-- Search posts by content
SELECT * FROM posts WHERE content LIKE '%Flutter%' ORDER BY created_at DESC;

-- Get posts created in the last 7 days
SELECT * FROM posts WHERE created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY) ORDER BY created_at DESC;

-- Get posts with author information
SELECT * FROM posts_with_authors ORDER BY created_at DESC;

-- =============================================
-- STATISTICS QUERIES
-- =============================================

-- Get user statistics
SELECT * FROM user_stats ORDER BY posts_count DESC;

-- Get most active users (by post count)
SELECT * FROM user_stats ORDER BY posts_count DESC LIMIT 10;

-- Get users with most likes received
SELECT * FROM user_stats ORDER BY total_likes_received DESC LIMIT 10;

-- Get posts from the last 24 hours
SELECT * FROM posts WHERE created_at >= DATE_SUB(NOW(), INTERVAL 1 DAY) ORDER BY created_at DESC;

-- Get posts from a specific date range
SELECT * FROM posts 
WHERE created_at BETWEEN '2024-01-01' AND '2024-01-31' 
ORDER BY created_at DESC;

-- =============================================
-- PAGINATION QUERIES
-- =============================================

-- Get posts with pagination (page 1, 10 posts per page)
SELECT * FROM posts_with_authors 
ORDER BY created_at DESC 
LIMIT 10 OFFSET 0;

-- Get posts with pagination (page 2, 10 posts per page)
SELECT * FROM posts_with_authors 
ORDER BY created_at DESC 
LIMIT 10 OFFSET 10;

-- =============================================
-- UPDATE QUERIES
-- =============================================

-- Update likes count for a post (manual update - triggers handle this automatically)
-- UPDATE posts SET likes_count = likes_count + 1 WHERE id = 1;

-- Update comments count for a post (manual update - triggers handle this automatically)
-- UPDATE posts SET comments_count = comments_count + 1 WHERE id = 1;

-- Update user bio
-- UPDATE users SET bio = 'Updated bio text' WHERE id = 1;

-- =============================================
-- ANALYTICS QUERIES
-- =============================================

-- Get daily post count for the last 7 days
SELECT 
    DATE(created_at) as date,
    COUNT(*) as posts_count
FROM posts 
WHERE created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
GROUP BY DATE(created_at)
ORDER BY date DESC;

-- Get posts by hour of day (to find peak activity times)
SELECT 
    HOUR(created_at) as hour,
    COUNT(*) as posts_count
FROM posts 
GROUP BY HOUR(created_at)
ORDER BY hour;

-- Get average likes per post by author
SELECT 
    u.username,
    u.display_name,
    COUNT(p.id) as posts_count,
    AVG(p.likes_count) as avg_likes_per_post
FROM users u
JOIN posts p ON u.id = p.author_id
GROUP BY u.id, u.username, u.display_name
HAVING posts_count > 0
ORDER BY avg_likes_per_post DESC;
