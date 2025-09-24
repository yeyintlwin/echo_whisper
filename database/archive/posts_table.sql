-- Posts table for Echo Whisper app
-- This table stores all posts created by users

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
    INDEX idx_comments_count (comments_count)
);

-- Optional: Add foreign key constraint if you have a users table
-- ALTER TABLE posts ADD CONSTRAINT fk_posts_author 
-- FOREIGN KEY (author_id) REFERENCES users(id) ON DELETE CASCADE;

-- Sample data insertion (based on your current JSON data)
INSERT INTO posts (content, author_id, created_at, updated_at, likes_count, comments_count) VALUES
('🌟 Just having a great day! Keep smiling everyone!', 1, '2024-01-01 12:00:00', '2024-01-01 12:00:00', 12, 3),
('Just completed my first Flutter app! It''s amazing how quickly you can build beautiful apps with Flutter. The hot reload feature is a game changer for development. What should I build next? 📱✨', 2, '2024-01-01 11:45:00', '2024-01-01 11:45:00', 34, 7),
('Today I want to share my thoughts on the future of mobile development. With the rapid advancement of AI and machine learning, we''re seeing incredible innovations in how we build and deploy applications. Flutter has been a game-changer for cross-platform development, allowing us to create beautiful, performant apps for both iOS and Android from a single codebase. The community around Flutter is amazing, and the ecosystem continues to grow with new packages and tools being released regularly. I''m excited to see what the next few years will bring to mobile development! 🚀', 1, '2024-01-01 10:30:00', '2024-01-01 10:30:00', 56, 12),
('Just finished reading about the latest updates to React Native. The new architecture looks promising! 🔥', 3, '2024-01-01 09:15:00', '2024-01-01 09:15:00', 23, 5),
('Nothing beats a good cup of coffee while debugging code ☕️', 4, '2024-01-01 08:45:00', '2024-01-01 08:45:00', 18, 2),
('Working on a new side project this weekend. Can''t wait to share it with everyone! 💻', 5, '2024-01-01 07:20:00', '2024-01-01 07:20:00', 29, 8),
('Started learning about microservices architecture today. The concepts are fascinating! 🏗️', 6, '2024-01-01 06:10:00', '2024-01-01 06:10:00', 15, 4),
('Found some amazing design patterns today. The attention to detail in modern UI design is incredible! 🎨', 7, '2024-01-01 05:30:00', '2024-01-01 05:30:00', 41, 9),
('Always remember to keep your dependencies updated! Security vulnerabilities can be lurking in outdated packages. 🔒', 8, '2024-01-01 04:45:00', '2024-01-01 04:45:00', 37, 6),
('Working with large datasets today. The insights we can extract from data are truly remarkable! 📊', 9, '2024-01-01 03:20:00', '2024-01-01 03:20:00', 22, 3),
('useEffect and useState are becoming second nature now. React hooks are so powerful! ⚛️', 10, '2024-01-01 02:15:00', '2024-01-01 02:15:00', 31, 7),
('Good documentation is worth its weight in gold. Taking time to write clear docs saves so much time later! 📚', 11, '2024-01-01 01:00:00', '2024-01-01 01:00:00', 26, 5),
('Just discovered the power of TypeScript! Type safety is a game changer for large codebases. 🎯', 12, '2024-01-02 14:30:00', '2024-01-02 14:30:00', 45, 8),
('Working on a new feature that will revolutionize how users interact with our app. Can''t wait to share it! 🚀', 1, '2024-01-02 16:45:00', '2024-01-02 16:45:00', 67, 15),
('Debugging session complete! Found the bug after 3 hours of investigation. The satisfaction is real! 🐛✅', 5, '2024-01-02 18:20:00', '2024-01-02 18:20:00', 23, 4),
('Learning about Docker containers today. The isolation and portability features are amazing! 🐳', 8, '2024-01-03 09:15:00', '2024-01-03 09:15:00', 34, 7),
('Code review session was incredibly helpful. Fresh eyes always catch things you miss! 👀', 3, '2024-01-03 11:30:00', '2024-01-03 11:30:00', 19, 3),
('Just implemented a new caching strategy. Performance improvements are already visible! ⚡', 7, '2024-01-03 13:45:00', '2024-01-03 13:45:00', 52, 12),
('Pair programming session was fantastic! Two minds are definitely better than one. 🤝', 9, '2024-01-03 15:20:00', '2024-01-03 15:20:00', 28, 6),
('Refactoring legacy code is like archaeology - you never know what treasures you''ll find! 🏺', 2, '2024-01-04 10:00:00', '2024-01-04 10:00:00', 41, 9),
('Just finished setting up CI/CD pipeline. Automated deployments are the future! 🔄', 6, '2024-01-04 12:15:00', '2024-01-04 12:15:00', 38, 8),
('Database optimization complete! Query performance improved by 300%. Numbers don''t lie! 📊', 4, '2024-01-04 14:30:00', '2024-01-04 14:30:00', 56, 11),
('User feedback session was eye-opening. Always listen to your users - they know what they want! 👥', 10, '2024-01-04 16:45:00', '2024-01-04 16:45:00', 33, 7),
('Just learned about GraphQL. The flexibility compared to REST is incredible! 🔗', 11, '2024-01-05 08:30:00', '2024-01-05 08:30:00', 47, 10),
('Security audit completed. Found and fixed 5 potential vulnerabilities. Stay secure! 🔒', 12, '2024-01-05 10:45:00', '2024-01-05 10:45:00', 62, 14),
('Mobile app testing on different devices revealed some interesting edge cases. Testing is crucial! 📱', 1, '2024-01-05 13:00:00', '2024-01-05 13:00:00', 29, 5),
('Just discovered a new design pattern that solved a complex problem elegantly. Patterns are powerful! 🎨', 5, '2024-01-05 15:15:00', '2024-01-05 15:15:00', 44, 8),
('API rate limiting implemented. Protecting our servers from abuse while maintaining good UX! 🛡️', 8, '2024-01-06 09:00:00', '2024-01-06 09:00:00', 37, 6),
('Just finished reading about microservices best practices. The distributed architecture insights are gold! 🏗️', 3, '2024-01-06 11:30:00', '2024-01-06 11:30:00', 51, 13),
('Performance monitoring setup complete. Now we can catch issues before users notice them! 📈', 7, '2024-01-06 14:00:00', '2024-01-06 14:00:00', 43, 9);

-- Useful queries for the posts table:

-- Get all posts ordered by creation date (newest first)
-- SELECT * FROM posts ORDER BY created_at DESC;

-- Get posts by a specific author
-- SELECT * FROM posts WHERE author_id = 1 ORDER BY created_at DESC;

-- Get most liked posts
-- SELECT * FROM posts ORDER BY likes_count DESC LIMIT 10;

-- Get posts with most comments
-- SELECT * FROM posts ORDER BY comments_count DESC LIMIT 10;

-- Search posts by content
-- SELECT * FROM posts WHERE content LIKE '%Flutter%' ORDER BY created_at DESC;

-- Get posts created in the last 7 days
-- SELECT * FROM posts WHERE created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY) ORDER BY created_at DESC;

-- Update likes count for a post
-- UPDATE posts SET likes_count = likes_count + 1 WHERE id = '1';

-- Update comments count for a post
-- UPDATE posts SET comments_count = comments_count + 1 WHERE id = '1';
