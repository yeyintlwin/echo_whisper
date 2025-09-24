# Echo Whisper

A modern social app built with Flutter, featuring real-time messaging, post sharing, and user interactions with full API integration.

## ✨ Features

- **📱 Social Feed**: Share posts and interact with content
- **💬 Real-time Messaging**: Connect with friends and family
- **👤 User Profiles**: Customizable profiles with rich information
- **🎨 Theme Customization**: Personalize your app experience
- **🌐 Cross-platform**: Works on iOS, Android, Web, and Desktop
- **🔄 API Integration**: Real-time data from backend API
- **📄 Pagination**: Smooth infinite scrolling with loading indicators
- **🔄 Pull-to-Refresh**: Refresh content with swipe gesture
- **🗄️ Database Ready**: Complete SQL database schema included

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (^3.8.1)
- Dart SDK
- Android Studio / VS Code
- MySQL (for database setup)

### Installation

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd echo_whisper
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Set up the database** (see Database Setup section below)

4. **Configure API endpoint** (see API Configuration section below)

5. **Run the app**

   ```bash
   flutter run
   ```

## 🗄️ Database Setup

The app includes a complete MySQL database schema with sample data.

### Quick Setup

1. **Install MySQL** on your system
2. **Run the setup script**:

   ```bash
   mysql -u your_username -p < database/setup.sql
   ```

### Database Features

- **Users table** with profiles and avatars
- **Posts table** with content and metadata
- **Comments system** for post interactions
- **Notifications system** for user engagement
- **Views** for optimized queries (`posts_with_authors`, `user_stats`)
- **Sample data** for testing and development

### Database Files

- `database/schema.sql` - Complete database schema
- `database/setup.sql` - One-command setup script
- `database/seed_*.sql` - Sample data files
- `database/views.sql` - Database views
- `database/queries.sql` - Useful SQL queries

For detailed database documentation, see `database/README.md`.

## 🔌 API Integration

The app is fully integrated with a REST API for real-time data.

### API Configuration

Update `lib/config/api_config.dart` to point to your API:

```dart
class ApiConfig {
  static const String baseUrl = 'http://your-server.com/api';
  static const int defaultPostsPerPage = 10;
}
```

### API Features

- **Posts endpoint**: `GET /api/posts?limit=10&offset=0`
- **Pagination support**: Offset-based pagination
- **Pull-to-refresh**: Refresh data from API
- **Error handling**: User-friendly error messages
- **Display names**: Support for user display names
- **Avatar URLs**: User profile pictures

### Supported API Response Formats

The app handles multiple response formats:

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
      "likes_count": 5,
      "comments_count": 2
    }
  ]
}
```

For complete API documentation, see `API_INTEGRATION.md`.

## 📱 App Structure

```
lib/
├── config/           # Configuration files
├── data/            # JSON data files (for development)
├── database/        # SQL database files
├── models/          # Data models
├── screens/         # App screens
├── services/        # API and data services
├── utils/           # Utility functions
└── widgets/        # Reusable widgets
```

## 🛠️ Development

### Key Components

- **HomeScreen**: Main feed with API integration and pagination
- **ApiService**: HTTP client for API communication
- **DataService**: Local data management
- **PostItem**: Post display widget with interactions
- **Database**: Complete MySQL schema with views

### API Development

To test the API integration:

1. **Start your API server** on `http://localhost:8080`
2. **Ensure your endpoint** returns posts in the expected format
3. **Run the Flutter app** - Posts will load from API
4. **Test pagination** by scrolling down
5. **Test refresh** by pulling down

### Database Development

Use the included SQL files for development:

```sql
-- Test the posts_with_authors view
SELECT * FROM posts_with_authors ORDER BY created_at DESC LIMIT 10;

-- Check user statistics
SELECT * FROM user_stats;
```

## 📚 Documentation

- **API Integration**: `API_INTEGRATION.md` - Complete API setup guide
- **Database**: `database/README.md` - Database setup and troubleshooting
- **Database Schema**: `database/schema.sql` - Complete database structure

## 🔧 Troubleshooting

### Common Issues

1. **API Connection Failed**
   - Check your API server is running
   - Verify the base URL in `api_config.dart`
   - Check network connectivity

2. **Database Connection Issues**
   - Ensure MySQL is running
   - Check database credentials
   - Run the setup script again

3. **Posts Not Loading**
   - Check API response format
   - Verify endpoint URL
   - Check console for error messages

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For help and support:

- Check the documentation files
- Review the troubleshooting section
- Open an issue on GitHub

---

**Built with ❤️ using Flutter**
