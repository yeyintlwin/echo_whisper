-- Echo Whisper Database - Fix Views Script
-- This script recreates the views if they are missing
-- Use this if you exported to a server and lost the views

USE echo_whisper;

-- Drop existing views if they exist
DROP VIEW IF EXISTS posts_with_authors;
DROP VIEW IF EXISTS user_stats;

-- =============================================
-- RECREATE VIEWS
-- =============================================

-- View for posts with author information
CREATE VIEW posts_with_authors AS
SELECT 
    p.id,
    p.content,
    p.author_id,
    u.username,
    u.display_name,
    u.bio,
    u.avatar_url,
    p.created_at,
    p.updated_at,
    p.likes_count,
    p.comments_count
FROM posts p
JOIN users u ON p.author_id = u.id;

-- View for user statistics
CREATE VIEW user_stats AS
SELECT 
    u.id,
    u.username,
    u.display_name,
    u.created_at,
    COUNT(p.id) as posts_count,
    COALESCE(SUM(p.likes_count), 0) as total_likes_received,
    COALESCE(SUM(p.comments_count), 0) as total_comments_received
FROM users u
LEFT JOIN posts p ON u.id = p.author_id
GROUP BY u.id, u.username, u.display_name, u.created_at;

-- =============================================
-- VERIFICATION
-- =============================================

-- Verify views were created successfully
SELECT 'Views recreated successfully!' as message;

-- Test posts_with_authors view
SELECT COUNT(*) as posts_with_authors_count FROM posts_with_authors;

-- Test user_stats view  
SELECT COUNT(*) as user_stats_count FROM user_stats;

-- Show all views in the database
SHOW FULL TABLES WHERE Table_type = 'VIEW';

-- Test a sample query from posts_with_authors
SELECT id, username, display_name, content, likes_count, comments_count 
FROM posts_with_authors 
ORDER BY created_at DESC 
LIMIT 5;

-- Test a sample query from user_stats
SELECT username, display_name, posts_count, total_likes_received, total_comments_received 
FROM user_stats 
ORDER BY posts_count DESC 
LIMIT 5;
