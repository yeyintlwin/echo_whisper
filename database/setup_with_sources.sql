-- Echo Whisper Database Setup Script (Alternative with SOURCE commands)
-- This script creates the database and sets up the complete schema using SOURCE commands
-- Note: Run this from the database directory or adjust paths accordingly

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

-- Source the schema file (adjust path as needed)
SOURCE schema.sql;

-- Source the seed data files (adjust paths as needed)
SOURCE seed_users.sql;
SOURCE seed_posts.sql;

-- Create views after data insertion
SOURCE views.sql;

-- Display setup completion message
SELECT 'Echo Whisper database setup completed successfully!' as message;
