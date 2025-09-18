import 'package:flutter/material.dart';

class ReactionsBar extends StatelessWidget {
  final List<Map<String, dynamic>> reactions;
  final String? selectedReaction;
  final ValueChanged<String> onReactionSelected;

  const ReactionsBar({
    super.key,
    required this.reactions,
    required this.selectedReaction,
    required this.onReactionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('fb-reactions-bar'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width - 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(reactions.length, (i) {
            final reaction = reactions[i];
            final isSelected = selectedReaction == reaction['label'];
            return GestureDetector(
              onTap: () => onReactionSelected(reaction['label']),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.7, end: 1.0),
                  duration: Duration(milliseconds: 200 + i * 50),
                  curve: Curves.elasticOut,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: CircleAvatar(
                    backgroundColor: isSelected
                        ? reaction['color'].withValues(alpha: 0.15)
                        : Colors.white,
                    radius: isSelected ? 24 : 20,
                    child: Icon(
                      reaction['icon'],
                      color: reaction['color'],
                      size: isSelected ? 28 : 24,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
