import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'base_screen.dart';
import '../models/post.dart';
import '../models/user.dart';
import '../services/data_service.dart';
import '../services/user_data_service.dart';
import '../widgets/post_item.dart';
import '../services/current_user_service.dart';

class ProfileScreen extends StatefulWidget {
  final int? userId;
  final bool isCurrentUser;

  const ProfileScreen({super.key, this.userId, this.isCurrentUser = true});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  User? _user;
  List<Post> _userPosts = [];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    // Determine the user ID to load
    final userId =
        widget.userId ??
        CurrentUserService
            .currentUserId; // Default to current user if not specified

    // Get user data based on userId - in a real app, this would come from API
    final userData = _getUserData(userId);

    _user = User(
      id: userId,
      username: userData['username'],
      email: userData['email'],
      displayName: userData['displayName'],
      avatarUrl: userData['avatarUrl'],
      bio: userData['bio'],
      postsCount: 0, // Will be updated when posts are loaded
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      updatedAt: DateTime.now(),
    );

    _loadUserPosts();
  }

  Map<String, dynamic> _getUserData(int userId) {
    if (userId == CurrentUserService.currentUserId) {
      // Use the current user service for dynamic data
      final currentUser = CurrentUserService.currentUser;
      return {
        'username': currentUser.username,
        'email': currentUser.email,
        'displayName': currentUser.displayName,
        'avatarUrl': currentUser.avatarUrl,
        'bio': currentUser.bio,
      };
    } else {
      // Get user data from UserDataService
      final user = UserDataService.getUserById(userId);
      if (user != null) {
        return {
          'username': user.username,
          'email': user.email,
          'displayName': user.displayName,
          'avatarUrl': user.avatarUrl,
          'bio': user.bio,
        };
      } else {
        // Fallback for unknown users
        return {
          'username': 'Unknown User',
          'email': 'unknown@example.com',
          'displayName': 'Unknown User',
          'avatarUrl':
              'https://ui-avatars.com/api/?name=Unknown&background=607D8B&color=fff&size=100',
          'bio': 'This user profile is not available.',
        };
      }
    }
  }

  void _loadUserPosts() {
    // Filter posts to show only this user's posts
    final userId = widget.userId ?? CurrentUserService.currentUserId;
    _userPosts = DataService.getPostsByUser(userId);

    // Update posts count
    if (_user != null) {
      _user = _user!.copyWith(postsCount: _userPosts.length);
    }
  }

  void _deletePost(String postId) {
    if (!widget.isCurrentUser) return; // Only current user can delete posts

    // Delete from data service
    DataService.deletePost(postId);

    setState(() {
      _userPosts.removeWhere((post) => post.id == postId);
      if (_user != null) {
        _user = _user!.copyWith(postsCount: _userPosts.length);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Post deleted successfully'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _navigateToUserProfile(int userId) {
    // For demo purposes, we'll consider the current user ID as the current user
    final isCurrentUser = userId == CurrentUserService.currentUserId;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ProfileScreen(userId: userId, isCurrentUser: isCurrentUser),
      ),
    );
  }

  void _changeAvatar() {
    // For demo purposes, we'll show a dialog with different avatar options
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Change Avatar'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Choose a new avatar:'),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  _buildAvatarOption(
                    'https://ui-avatars.com/api/?name=Alice&background=9C27B0&color=fff&size=100',
                  ),
                  _buildAvatarOption(
                    'https://ui-avatars.com/api/?name=Alice&background=2196F3&color=fff&size=100',
                  ),
                  _buildAvatarOption(
                    'https://ui-avatars.com/api/?name=Alice&background=4CAF50&color=fff&size=100',
                  ),
                  _buildAvatarOption(
                    'https://ui-avatars.com/api/?name=Alice&background=FF9800&color=fff&size=100',
                  ),
                  _buildAvatarOption(
                    'https://ui-avatars.com/api/?name=Alice&background=E91E63&color=fff&size=100',
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAvatarOption(String avatarUrl) {
    return GestureDetector(
      onTap: () {
        // Update the current user's avatar
        CurrentUserService.updateAvatarUrl(avatarUrl);

        // Update the local user data
        setState(() {
          _user = _user!.copyWith(avatarUrl: avatarUrl);
        });

        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Avatar updated successfully!')),
        );
      },
      child: CircleAvatar(radius: 25, backgroundImage: NetworkImage(avatarUrl)),
    );
  }

  Future<void> _refreshProfile() async {
    // Visual refresh only - no actual data reloading
    await Future.delayed(const Duration(milliseconds: 1000));
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return BaseScreen(
      appBar: AppBar(
        title: Text(
          widget.isCurrentUser
              ? 'Your Profile'
              : '${_user!.displayName ?? _user!.username}\'s Profile',
        ),
        actions: widget.isCurrentUser
            ? [
                IconButton(
                  icon: Icon(
                    _isEditing
                        ? CupertinoIcons.check_mark
                        : CupertinoIcons.pencil,
                  ),
                  onPressed: () {
                    setState(() {
                      _isEditing = !_isEditing;
                    });
                    if (!_isEditing) {
                      // Save changes here
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Profile updated successfully!'),
                        ),
                      );
                    }
                  },
                ),
              ]
            : null,
      ),
      child: RefreshIndicator(
        onRefresh: _refreshProfile,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profile Image Section
                Stack(
                  children: [
                    GestureDetector(
                      onTap: _isEditing && widget.isCurrentUser
                          ? _changeAvatar
                          : null,
                      child: CircleAvatar(
                        radius: 60,
                        backgroundImage: _user!.avatarUrl != null
                            ? NetworkImage(_user!.avatarUrl!)
                            : null,
                        onBackgroundImageError: (exception, stackTrace) {
                          // Handle image loading error
                        },
                      ),
                    ),
                    if (_isEditing && widget.isCurrentUser)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _changeAvatar,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              CupertinoIcons.camera,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),

                // Profile Name
                if (_isEditing && widget.isCurrentUser)
                  TextFormField(
                    initialValue: _user!.displayName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (value) {
                      setState(() {
                        _user = _user!.copyWith(displayName: value);
                      });
                    },
                  )
                else
                  Text(
                    _user!.displayName ?? _user!.username,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                const SizedBox(height: 8),

                // Bio
                if (_isEditing && widget.isCurrentUser)
                  TextFormField(
                    initialValue: _user!.bio,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: 'Add a bio...',
                    ),
                    onChanged: (value) {
                      setState(() {
                        _user = _user!.copyWith(bio: value);
                      });
                    },
                  )
                else
                  Text(
                    _user!.bio ?? '',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),

                const SizedBox(height: 32),

                // User Posts Section
                SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.isCurrentUser
                            ? 'My Posts'
                            : '${_user!.displayName ?? _user!.username}\'s Posts',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (_userPosts.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              Icon(
                                CupertinoIcons.doc_text,
                                size: 64,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant
                                    .withValues(alpha: 0.5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No posts yet',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.isCurrentUser
                                    ? 'Create your first post to get started!'
                                    : 'This user hasn\'t posted anything yet.',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _userPosts.length,
                          itemBuilder: (context, index) {
                            final post = _userPosts[index];
                            return PostItem(
                              post: post,
                              onDelete: widget.isCurrentUser
                                  ? () => _deletePost(post.id)
                                  : null,
                              onAuthorTap: () =>
                                  _navigateToUserProfile(post.authorId),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
