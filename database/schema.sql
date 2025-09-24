-- Echo Whisper Database Schema
-- This file contains the complete database schema for the Echo Whisper app

-- =============================================
-- USERS TABLE
-- =============================================
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    display_name VARCHAR(100) NULL,
    bio TEXT NULL,
    avatar_url VARCHAR(500) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Indexes for better query performance
    INDEX idx_username (username),
    INDEX idx_display_name (display_name),
    INDEX idx_created_at (created_at)
);

-- =============================================
-- POSTS TABLE
-- =============================================
CREATE TABLE posts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    content TEXT NOT NULL,
    author_id INT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    likes_count INT NOT NULL DEFAULT 0,
    comments_count INT NOT NULL DEFAULT 0,
    
    -- Indexes for better query performance
    INDEX idx_author_id (author_id),
    INDEX idx_created_at (created_at),
    INDEX idx_likes_count (likes_count),
    INDEX idx_comments_count (comments_count),
    
    -- Foreign key constraint
    CONSTRAINT fk_posts_author 
        FOREIGN KEY (author_id) REFERENCES users(id) ON DELETE CASCADE
);

-- =============================================
-- COMMENTS TABLE (for future use)
-- =============================================
CREATE TABLE comments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    content TEXT NOT NULL,
    post_id INT NOT NULL,
    author_id INT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Indexes
    INDEX idx_post_id (post_id),
    INDEX idx_author_id (author_id),
    INDEX idx_created_at (created_at),
    
    -- Foreign key constraints
    CONSTRAINT fk_comments_post 
        FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE,
    CONSTRAINT fk_comments_author 
        FOREIGN KEY (author_id) REFERENCES users(id) ON DELETE CASCADE
);

-- =============================================
-- LIKES TABLE (for future use)
-- =============================================
CREATE TABLE likes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Indexes
    INDEX idx_post_id (post_id),
    INDEX idx_user_id (user_id),
    INDEX idx_created_at (created_at),
    
    -- Foreign key constraints
    CONSTRAINT fk_likes_post 
        FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE,
    CONSTRAINT fk_likes_user 
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    
    -- Ensure a user can only like a post once
    UNIQUE KEY unique_user_post_like (user_id, post_id)
);

-- =============================================
-- TRIGGERS FOR AUTOMATIC COUNT UPDATES
-- =============================================

-- Trigger to update comments_count when a comment is added
DELIMITER //
CREATE TRIGGER update_comments_count_insert
    AFTER INSERT ON comments
    FOR EACH ROW
BEGIN
    UPDATE posts 
    SET comments_count = comments_count + 1 
    WHERE id = NEW.post_id;
END//

-- Trigger to update comments_count when a comment is deleted
CREATE TRIGGER update_comments_count_delete
    AFTER DELETE ON comments
    FOR EACH ROW
BEGIN
    UPDATE posts 
    SET comments_count = comments_count - 1 
    WHERE id = OLD.post_id;
END//

-- Trigger to update likes_count when a like is added
CREATE TRIGGER update_likes_count_insert
    AFTER INSERT ON likes
    FOR EACH ROW
BEGIN
    UPDATE posts 
    SET likes_count = likes_count + 1 
    WHERE id = NEW.post_id;
END//

-- Trigger to update likes_count when a like is removed
CREATE TRIGGER update_likes_count_delete
    AFTER DELETE ON likes
    FOR EACH ROW
BEGIN
    UPDATE posts 
    SET likes_count = likes_count - 1 
    WHERE id = OLD.post_id;
END//

DELIMITER ;

-- =============================================
-- USEFUL VIEWS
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
