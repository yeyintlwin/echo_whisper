-- Echo Whisper Database Setup Script
-- This script creates the database and sets up the complete schema

-- Create database
CREATE DATABASE IF NOT EXISTS echo_whisper;
USE echo_whisper;

-- Drop existing tables if they exist (for clean setup)
DROP TABLE IF EXISTS likes;
DROP TABLE IF EXISTS comments;
DROP TABLE IF EXISTS posts;
DROP TABLE IF EXISTS users;

-- Drop existing triggers if they exist
DROP TRIGGER IF EXISTS update_comments_count_insert;
DROP TRIGGER IF EXISTS update_comments_count_delete;
DROP TRIGGER IF EXISTS update_likes_count_insert;
DROP TRIGGER IF EXISTS update_likes_count_delete;

-- Drop existing views if they exist
DROP VIEW IF EXISTS posts_with_authors;
DROP VIEW IF EXISTS user_stats;

-- Source the schema file
SOURCE schema.sql;

-- Insert sample users
INSERT INTO users (username, display_name, bio, avatar_url, created_at, updated_at) VALUES
('Alice', 'Alice', 'Flutter developer and coffee enthusiast ☕', 'https://ui-avatars.com/api/?name=Alice&background=9C27B0&color=fff&size=100', '2023-01-01 00:00:00', '2024-01-01 00:00:00'),
('Bob', 'Bob', 'Mobile app developer and tech enthusiast', 'https://ui-avatars.com/api/?name=Bob&background=2196F3&color=fff&size=100', '2023-01-02 00:00:00', '2024-01-01 00:00:00'),
('Jane Smith', 'Jane Smith', 'UI/UX designer passionate about creating beautiful experiences', 'https://ui-avatars.com/api/?name=Jane+Smith&background=4CAF50&color=fff&size=100', '2023-01-03 00:00:00', '2024-01-01 00:00:00'),
('Mike Johnson', 'Mike Johnson', 'Backend developer and database enthusiast', 'https://ui-avatars.com/api/?name=Mike+Johnson&background=FF9800&color=fff&size=100', '2023-01-04 00:00:00', '2024-01-01 00:00:00'),
('Sarah Wilson', 'Sarah Wilson', 'Full-stack developer and open source contributor', 'https://ui-avatars.com/api/?name=Sarah+Wilson&background=E91E63&color=fff&size=100', '2023-01-05 00:00:00', '2024-01-01 00:00:00'),
('David Brown', 'David Brown', 'DevOps engineer and cloud architecture expert', 'https://ui-avatars.com/api/?name=David+Brown&background=795548&color=fff&size=100', '2023-01-06 00:00:00', '2024-01-01 00:00:00'),
('Lisa Davis', 'Lisa Davis', 'Product manager and user research advocate', 'https://ui-avatars.com/api/?name=Lisa+Davis&background=607D8B&color=fff&size=100', '2023-01-07 00:00:00', '2024-01-01 00:00:00'),
('Tom Anderson', 'Tom Anderson', 'Security researcher and cybersecurity consultant', 'https://ui-avatars.com/api/?name=Tom+Anderson&background=3F51B5&color=fff&size=100', '2023-01-08 00:00:00', '2024-01-01 00:00:00'),
('Emma Taylor', 'Emma Taylor', 'Data scientist and machine learning engineer', 'https://ui-avatars.com/api/?name=Emma+Taylor&background=009688&color=fff&size=100', '2023-01-09 00:00:00', '2024-01-01 00:00:00'),
('Chris Martinez', 'Chris Martinez', 'Frontend developer and React specialist', 'https://ui-avatars.com/api/?name=Chris+Martinez&background=FF5722&color=fff&size=100', '2023-01-10 00:00:00', '2024-01-01 00:00:00'),
('Amy Lee', 'Amy Lee', 'Content creator and technical writer', 'https://ui-avatars.com/api/?name=Amy+Lee&background=9C27B0&color=fff&size=100', '2023-01-11 00:00:00', '2024-01-01 00:00:00'),
('Ryan Kim', 'Ryan Kim', 'Game developer and Unity expert', 'https://ui-avatars.com/api/?name=Ryan+Kim&background=673AB7&color=fff&size=100', '2023-01-12 00:00:00', '2024-01-01 00:00:00'),
('Jessica White', 'Jessica White', 'QA engineer and testing automation specialist', 'https://ui-avatars.com/api/?name=Jessica+White&background=E91E63&color=fff&size=100', '2023-01-13 00:00:00', '2024-01-01 00:00:00'),
('Alex Chen', 'Alex Chen', 'Blockchain developer and cryptocurrency enthusiast', 'https://ui-avatars.com/api/?name=Alex+Chen&background=2196F3&color=fff&size=100', '2023-01-14 00:00:00', '2024-01-01 00:00:00');

-- Insert sample posts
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

-- Create views after data insertion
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

-- Verify views were created successfully
SELECT 'Views created successfully!' as message;
SELECT COUNT(*) as posts_with_authors_count FROM posts_with_authors;
SELECT COUNT(*) as user_stats_count FROM user_stats;

-- Display setup completion message
SELECT 'Echo Whisper database setup completed successfully!' as message;
