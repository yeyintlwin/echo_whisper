# Echo Whisper Database

This directory contains the complete database schema and setup files for the Echo Whisper app.

## File Structure

```
database/
├── README.md                    # This file - database documentation
├── setup.sql                   # Complete database setup script (recommended)
├── setup_with_sources.sql      # Alternative setup using SOURCE commands
├── schema.sql                  # Database schema with tables, triggers, and views
├── views.sql                   # Database views (posts_with_authors, user_stats)
├── fix_views.sql               # Script to recreate missing views
├── seed_users.sql              # Sample user data
├── seed_posts.sql              # Sample post data
├── queries.sql                 # Useful database queries
└── archive/                    # Archived original files
    ├── posts_table.sql
    └── users_table.sql
```

## Quick Start

### Option 1: Complete Setup (Recommended)

```bash
mysql -u your_username -p < setup.sql
```

This single command creates the database, schema, and loads all sample data.

### Option 2: Modular Setup with SOURCE commands

```bash
cd database
mysql -u your_username -p < setup_with_sources.sql
```

This uses SOURCE commands to include separate files (run from database directory).

### Option 3: Individual Files

```bash
mysql -u your_username -p < schema.sql
mysql -u your_username -p < seed_users.sql
mysql -u your_username -p < seed_posts.sql
```

Run each file individually for more control.

## Database Schema

### Tables

#### `users`

- `id` (INT, AUTO_INCREMENT, PRIMARY KEY)
- `username` (VARCHAR(50), UNIQUE, NOT NULL)
- `display_name` (VARCHAR(100), NULL)
- `bio` (TEXT, NULL)
- `avatar_url` (VARCHAR(500), NULL)
- `created_at` (TIMESTAMP, DEFAULT CURRENT_TIMESTAMP)
- `updated_at` (TIMESTAMP, AUTO UPDATE)

#### `posts`

- `id` (INT, AUTO_INCREMENT, PRIMARY KEY)
- `content` (TEXT, NOT NULL)
- `author_id` (INT, FOREIGN KEY to users.id)
- `created_at` (TIMESTAMP, DEFAULT CURRENT_TIMESTAMP)
- `updated_at` (TIMESTAMP, AUTO UPDATE)
- `likes_count` (INT, DEFAULT 0)
- `comments_count` (INT, DEFAULT 0)

#### `comments` (Future use)

- `id` (INT, AUTO_INCREMENT, PRIMARY KEY)
- `content` (TEXT, NOT NULL)
- `post_id` (INT, FOREIGN KEY to posts.id)
- `author_id` (INT, FOREIGN KEY to users.id)
- `created_at` (TIMESTAMP, DEFAULT CURRENT_TIMESTAMP)
- `updated_at` (TIMESTAMP, AUTO UPDATE)

#### `likes` (Future use)

- `id` (INT, AUTO_INCREMENT, PRIMARY KEY)
- `post_id` (INT, FOREIGN KEY to posts.id)
- `user_id` (INT, FOREIGN KEY to users.id)
- `created_at` (TIMESTAMP, DEFAULT CURRENT_TIMESTAMP)
- UNIQUE constraint on (user_id, post_id)

### Views

#### `posts_with_authors`

Combines posts with author information for easy querying.

#### `user_stats`

Provides user statistics including post counts and engagement metrics.

### Triggers

Automatic triggers update `likes_count` and `comments_count` in the posts table when likes or comments are added/removed.

## Sample Data

The database includes:

- **14 sample users** with various roles and backgrounds, each with unique avatar URLs
- **30 sample posts** with realistic content and engagement metrics
- **Proper relationships** between users and posts with foreign key constraints
- **Avatar URLs** generated using ui-avatars.com API with unique colors for each user
- **Realistic engagement data** including likes and comments counts

## Common Queries

See `queries.sql` for a comprehensive list of useful queries including:

- User lookups and searches
- Post retrieval with pagination
- Statistics and analytics
- Content search functionality

## Development Notes

- All tables use auto-incrementing integer primary keys
- Foreign key constraints ensure data integrity
- Indexes are optimized for common query patterns
- Timestamps are automatically managed
- Count fields are maintained by triggers for performance

## Troubleshooting

### Example Data Not Loading

If you encounter issues with sample data not being imported:

1. **Use the main setup script** (`setup.sql`) which includes all data inline
2. **Check file paths** if using `setup_with_sources.sql` - run from the database directory
3. **Verify database permissions** - ensure your MySQL user can create databases and tables
4. **Check for existing data** - the setup script drops existing tables for a clean install

### Views Missing After Export

If you exported to a server and lost the `posts_with_authors` and `user_stats` views:

1. **Run the fix script**: `mysql -u username -p < fix_views.sql`
2. **Or recreate manually**: `mysql -u username -p < views.sql`
3. **Verify views exist**: `SHOW FULL TABLES WHERE Table_type = 'VIEW';`

### Common Issues

- **SOURCE command errors**: Use `setup.sql` instead of `setup_with_sources.sql`
- **Permission denied**: Ensure your MySQL user has CREATE, DROP, and INSERT privileges
- **Foreign key errors**: The setup script handles table creation order automatically
- **Views missing**: Use `fix_views.sql` to recreate missing views

## Future Enhancements

The schema is designed to support future features:

- Comments system (table already created)
- Likes system (table already created)
- User following/followers
- Post categories/tags
- Media attachments
- Notifications system
