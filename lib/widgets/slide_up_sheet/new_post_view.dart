import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../services/current_user_service.dart';

class NewPostView extends StatelessWidget {
  final VoidCallback? onCancel;
  final VoidCallback? onPost;

  const NewPostView({super.key, this.onCancel, this.onPost});

  @override
  Widget build(BuildContext context) {
    final TextEditingController contentController = TextEditingController();
    return SafeArea(
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundImage: NetworkImage(
                    CurrentUserService.currentUserAvatarUrl,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  CurrentUserService.currentUserDisplayName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: CupertinoTextField(
                controller: contentController,
                placeholder: "What's on your mind?",
                maxLines: null,
                expands: true,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: CupertinoColors.systemGrey6,
                  borderRadius: BorderRadius.circular(8),
                ),
                textAlignVertical: TextAlignVertical.top,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: CupertinoButton.filled(
                onPressed:
                    onPost ??
                    () {
                      // Handle post submission
                      Navigator.of(context).pop();
                    },
                child: const Text('Post'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
