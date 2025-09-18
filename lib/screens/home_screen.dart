import 'package:flutter/material.dart';
import '../models/post.dart';
import '../widgets/post_item.dart';
import '../services/data_service.dart';
import '../widgets/slide_up_sheet/slide_up_sheet.dart';
import 'base_screen.dart';
import 'profile_screen.dart';
import '../services/current_user_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  final List<Post> _posts = [];
  bool _isLoading = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  // Simulate loading posts from an API
  Future<void> _loadPosts() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Add sample posts from data service
    final newPosts = DataService.getPosts();

    setState(() {
      _posts.addAll(newPosts);
      _isLoading = false;
    });
  }

  Future<void> _onRefresh() async {
    _posts.clear();
    await _loadPosts();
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

  void _deletePost(String postId) {
    // Delete from data service
    DataService.deletePost(postId);

    // Update local state
    setState(() {
      _posts.removeWhere((post) => post.id == postId);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Post deleted successfully'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BaseScreen(
      child: RefreshIndicator(
        onRefresh: _onRefresh,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: _posts.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                // Create Post Card
                return Card(
                  elevation: 0,
                  color: Theme.of(context).colorScheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  margin: const EdgeInsets.only(top: 16, bottom: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        useSafeArea: true,
                        backgroundColor: Theme.of(
                          context,
                        ).scaffoldBackgroundColor,
                        builder: (context) =>
                            const SlideUpSheet(type: SlideUpSheetType.newPost),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundImage: NetworkImage(
                              CurrentUserService.currentUserAvatarUrl,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Text(
                                "What's on your mind?",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: 0.7),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }
              final post = _posts[index - 1];
              return PostItem(
                post: post,
                onDelete: post.authorId == CurrentUserService.currentUserId
                    ? () => _deletePost(post.id)
                    : null,
                onAuthorTap: () => _navigateToUserProfile(post.authorId),
              );
            },
          ),
        ),
      ),
    );
  }
}
