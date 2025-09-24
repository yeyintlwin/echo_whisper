-- Users table for Echo Whisper app
-- This table stores all user accounts and profile information

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    display_name VARCHAR(100) NULL,
    bio TEXT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Indexes for better query performance
    INDEX idx_username (username),
    INDEX idx_display_name (display_name),
    INDEX idx_created_at (created_at)
);

-- Sample data insertion (based on your current JSON data)
INSERT INTO users (username, display_name, bio, created_at, updated_at) VALUES
('Alice', 'Alice', 'Flutter developer and coffee enthusiast ☕', '2023-01-01 00:00:00', '2024-01-01 00:00:00'),
('Bob', 'Bob', 'Mobile app developer and tech enthusiast', '2023-01-02 00:00:00', '2024-01-01 00:00:00'),
('Jane Smith', 'Jane Smith', 'UI/UX designer passionate about creating beautiful experiences', '2023-01-03 00:00:00', '2024-01-01 00:00:00'),
('Mike Johnson', 'Mike Johnson', 'Backend developer and database enthusiast', '2023-01-04 00:00:00', '2024-01-01 00:00:00'),
('Sarah Wilson', 'Sarah Wilson', 'Full-stack developer and open source contributor', '2023-01-05 00:00:00', '2024-01-01 00:00:00'),
('David Brown', 'David Brown', 'DevOps engineer and cloud architecture expert', '2023-01-06 00:00:00', '2024-01-01 00:00:00'),
('Lisa Davis', 'Lisa Davis', 'Product manager and user research advocate', '2023-01-07 00:00:00', '2024-01-01 00:00:00'),
('Tom Anderson', 'Tom Anderson', 'Security researcher and cybersecurity consultant', '2023-01-08 00:00:00', '2024-01-01 00:00:00'),
('Emma Taylor', 'Emma Taylor', 'Data scientist and machine learning engineer', '2023-01-09 00:00:00', '2024-01-01 00:00:00'),
('Chris Martinez', 'Chris Martinez', 'Frontend developer and React specialist', '2023-01-10 00:00:00', '2024-01-01 00:00:00'),
('Amy Lee', 'Amy Lee', 'Content creator and technical writer', '2023-01-11 00:00:00', '2024-01-01 00:00:00'),
('Ryan Kim', 'Ryan Kim', 'Game developer and Unity expert', '2023-01-12 00:00:00', '2024-01-01 00:00:00'),
('Jessica White', 'Jessica White', 'QA engineer and testing automation specialist', '2023-01-13 00:00:00', '2024-01-01 00:00:00'),
('Alex Chen', 'Alex Chen', 'Blockchain developer and cryptocurrency enthusiast', '2023-01-14 00:00:00', '2024-01-01 00:00:00');

-- Now we can add the foreign key constraint to the posts table
-- ALTER TABLE posts ADD CONSTRAINT fk_posts_author 
-- FOREIGN KEY (author_id) REFERENCES users(id) ON DELETE CASCADE;

-- Useful queries for the users table:

-- Get all users ordered by creation date (newest first)
-- SELECT * FROM users ORDER BY created_at DESC;

-- Get user by username
-- SELECT * FROM users WHERE username = 'Alice';

-- Search users by display name
-- SELECT * FROM users WHERE display_name LIKE '%Alice%';

-- Get users created in the last 30 days
-- SELECT * FROM users WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY);

-- Get user profile with post count
-- SELECT u.*, COUNT(p.id) as actual_posts_count 
-- FROM users u 
-- LEFT JOIN posts p ON u.id = p.author_id 
-- WHERE u.id = 1 
-- GROUP BY u.id;

-- Get all users with their latest post
-- SELECT u.*, p.content as latest_post, p.created_at as latest_post_date
-- FROM users u
-- LEFT JOIN posts p ON u.id = p.author_id
-- WHERE p.id = (
--     SELECT MAX(id) FROM posts WHERE author_id = u.id
-- )
-- ORDER BY u.created_at DESC;
