import 'package:flutter/material.dart';
import '../../models/post.dart';
import 'comments_screen.dart';
import 'package:flutter/cupertino.dart';
import 'new_post_view.dart';
import 'post_with_comments_view.dart';

enum SlideUpSheetType { comment, postWithComments, newPost }

class SlideUpSheet extends StatelessWidget {
  final SlideUpSheetType type;
  final Post? post;

  const SlideUpSheet({super.key, required this.type, this.post});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return SizedBox(
      // Adjust height based on keyboard visibility
      height: screenHeight * 0.9,
      child: Stack(
        children: [
          SafeArea(
            top: true,
            bottom: false,
            left: false,
            right: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const SizedBox(width: 16),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: Text(
                          _getTitle(),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(CupertinoIcons.xmark),
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: 'Cancel',
                    ),
                  ],
                ),
                const Divider(height: 1),
              ],
            ),
          ),
          Padding(
            // Add padding to account for keyboard height
            padding: EdgeInsets.only(top: 72.0),
            child: Builder(
              builder: (context) {
                return _buildSheetContent();
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getTitle() {
    switch (type) {
      case SlideUpSheetType.comment:
        return 'Comments';
      case SlideUpSheetType.postWithComments:
        return 'Post & Comments';
      case SlideUpSheetType.newPost:
        return 'New Post';
    }
  }

  Widget _buildSheetContent() {
    switch (type) {
      case SlideUpSheetType.comment:
        if (post != null) {
          return CommentsScreen(post: post!);
        } else {
          return const Center(child: Text('No post selected.'));
        }
      case SlideUpSheetType.postWithComments:
        if (post != null) {
          return PostWithCommentsView(post: post!);
        } else {
          return const Center(child: Text('No post selected.'));
        }
      case SlideUpSheetType.newPost:
        return NewPostView();
    }
  }
}
