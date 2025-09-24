import 'package:flutter/material.dart';
import '../models/post.dart';
import '../widgets/post_item.dart';
import '../services/data_service.dart';
import '../services/api_service.dart';
import '../config/api_config.dart';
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
  bool _isLoadingMore = false;
  bool _hasMorePosts = true;
  int _currentOffset = 0;
  static const int _postsPerPage = ApiConfig.defaultPostsPerPage;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  // Load posts from API with pagination
  Future<void> _loadPosts({bool isRefresh = false}) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      if (isRefresh) {
        _currentOffset = 0;
        _hasMorePosts = true;
      }
    });

    try {
      final response = await ApiService.fetchPosts(
        limit: _postsPerPage,
        offset: _currentOffset,
      );

      if (response.success) {
        setState(() {
          if (isRefresh) {
            _posts.clear();
          }
          _posts.addAll(response.data);
          _currentOffset += response.data.length;
          _hasMorePosts = response.data.length == _postsPerPage;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to load posts: ${response.message}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading posts: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Load more posts for pagination
  Future<void> _loadMorePosts() async {
    if (_isLoadingMore || !_hasMorePosts) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final response = await ApiService.fetchPosts(
        limit: _postsPerPage,
        offset: _currentOffset,
      );

      if (response.success) {
        setState(() {
          _posts.addAll(response.data);
          _currentOffset += response.data.length;
          _hasMorePosts = response.data.length == _postsPerPage;
          _isLoadingMore = false;
        });
      } else {
        setState(() {
          _isLoadingMore = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _onRefresh() async {
    await _loadPosts(isRefresh: true);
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

  Future<void> _deletePost(String postId) async {
    try {
      final response = await ApiService.deletePost(postId);

      if (response.success) {
        // Update local state
        setState(() {
          _posts.removeWhere((post) => post.id == postId);
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Post deleted successfully'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete post: ${response.message}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting post: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    // Show loading indicator for initial load
    if (_isLoading && _posts.isEmpty) {
      return BaseScreen(
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return BaseScreen(
      child: RefreshIndicator(
        onRefresh: _onRefresh,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: _posts.length + 1 + (_hasMorePosts ? 1 : 0),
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

              // Check if this is the loading indicator
              if (index == _posts.length + 1) {
                // Loading indicator for pagination
                if (_isLoadingMore) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                } else if (_hasMorePosts) {
                  // Trigger loading more posts when this item becomes visible
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _loadMorePosts();
                  });
                  return const SizedBox.shrink();
                } else {
                  return const SizedBox.shrink();
                }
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
