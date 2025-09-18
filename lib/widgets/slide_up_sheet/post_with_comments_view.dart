import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../models/post.dart';
import '../post_item.dart';
import '../../services/data_service.dart';
import '../../widgets/comment_item.dart';
import '../../services/current_user_service.dart';

class PostWithCommentsView extends StatefulWidget {
  final Post post;
  const PostWithCommentsView({super.key, required this.post});

  @override
  State<PostWithCommentsView> createState() => _PostWithCommentsViewState();
}

class _PostWithCommentsViewState extends State<PostWithCommentsView> {
  final TextEditingController textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  void _deletePost() {
    // Delete from data service
    DataService.deletePost(widget.post.id);

    Navigator.of(context).pop(); // Close the comments view
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Post deleted successfully'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    textController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void requestCommentFocus() {
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final comments = DataService.getCommentsForPost(widget.post.id);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: EdgeInsets.zero,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: PostItem(
                      post: widget.post,
                      enableTap: false,
                      onCommentPressed: requestCommentFocus,
                      showFullContent: true,
                      onDelete:
                          widget.post.authorId ==
                              CurrentUserService.currentUserId
                          ? _deletePost
                          : null,
                    ),
                  ),
                  ...comments.map(
                    (comment) => Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: CommentItem(comment: comment),
                    ),
                  ),
                ],
              ),
            ),
            AnimatedPadding(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: CupertinoColors.systemBackground,
                  border: Border(
                    top: BorderSide(
                      color: CupertinoColors.separator,
                      width: 0.5,
                    ),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: CupertinoTextField(
                        controller: textController,
                        focusNode: _focusNode,
                        placeholder: 'Add a comment...',
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        if (textController.text.isNotEmpty) {
                          // Handle comment submission
                          textController.clear();
                        }
                      },
                      child: const Icon(
                        CupertinoIcons.paperplane,
                        color: CupertinoColors.systemBlue,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
