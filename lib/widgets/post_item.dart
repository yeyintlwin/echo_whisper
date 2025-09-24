import 'package:flutter/material.dart';
import '../models/post.dart';
import 'slide_up_sheet/slide_up_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'reactions_bar.dart';
import '../services/current_user_service.dart';

class PostItem extends StatefulWidget {
  final Post post;
  final bool showActions;
  final bool enableTap;
  final VoidCallback? onCommentPressed;
  final bool showFullContent;
  final bool showDeleteMenu;
  final VoidCallback? onDelete;
  final VoidCallback? onAuthorTap;

  const PostItem({
    super.key,
    required this.post,
    this.showActions = true,
    this.enableTap = true,
    this.onCommentPressed,
    this.showFullContent = false,
    this.showDeleteMenu = false,
    this.onDelete,
    this.onAuthorTap,
  });

  @override
  State<PostItem> createState() => _PostItemState();
}

class _PostItemState extends State<PostItem> {
  OverlayEntry? _reactionsOverlayEntry;
  String? _selectedReaction;
  final GlobalKey _contentKey = GlobalKey();
  bool _showReactionsBar = false;

  void _showFullScreenModal(BuildContext context, SlideUpSheetType type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      // Use clipBehavior to ensure content doesn't overflow
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SlideUpSheet(type: type, post: widget.post),
    );
  }

  Widget _buildPostHeader(BuildContext context) {
    final String? avatarUrl = widget.post.authorAvatarUrl;
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IgnorePointer(
            ignoring: !widget.enableTap,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: widget.enableTap
                  ? () {
                      if (widget.onAuthorTap != null) {
                        widget.onAuthorTap!();
                      } else {
                        _showFullScreenModal(
                          context,
                          SlideUpSheetType.postWithComments,
                        );
                      }
                    }
                  : null,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    backgroundImage: avatarUrl != null
                        ? NetworkImage(avatarUrl)
                        : null,
                    child: avatarUrl == null
                        ? Icon(
                            CupertinoIcons.person,
                            color: Theme.of(context).colorScheme.onPrimary,
                            size: 24,
                          )
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.post.authorDisplayName ??
                            widget.post.authorUsername,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.post.createdAt.day}/${widget.post.createdAt.month}/${widget.post.createdAt.year} at ${widget.post.createdAt.hour}:${widget.post.createdAt.minute.toString().padLeft(2, '0')}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          PopupMenuButton<String>(
            icon: Icon(
              CupertinoIcons.ellipsis,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onSelected: (value) {
              final isCurrentUserPost =
                  widget.post.authorId == CurrentUserService.currentUserId;

              if (isCurrentUserPost &&
                  value == 'delete' &&
                  widget.onDelete != null) {
                _showDeleteConfirmation(context);
              } else {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('$value selected')));
              }
            },
            itemBuilder: (BuildContext context) {
              final isCurrentUserPost =
                  widget.post.authorId == CurrentUserService.currentUserId;
              return isCurrentUserPost
                  ? [
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(CupertinoIcons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ]
                  : [
                      PopupMenuItem<String>(
                        value: 'report',
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons.flag,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Report',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'block',
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons.clear_circled,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Block',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ];
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPostContent(BuildContext context) {
    final isShortContent = widget.post.content.length < 100;
    final isLongContent = widget.post.content.length > 200;

    if (isShortContent) {
      return IgnorePointer(
        ignoring: !widget.enableTap,
        child: GestureDetector(
          onTap: widget.enableTap
              ? () => _showFullScreenModal(
                  context,
                  SlideUpSheetType.postWithComments,
                )
              : null,
          child: Container(
            key: _contentKey,
            width: double.infinity,
            height: 200, // Fixed height for short content
            padding: EdgeInsets.zero,
            color: Theme.of(context).colorScheme.primary, // Bright purple
            child: Center(
              child: Text(
                widget.post.content,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  height: 1.5,
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    // For medium and long content, use default padding/layout and dynamic height
    return IgnorePointer(
      ignoring: !widget.enableTap,
      child: GestureDetector(
        onTap: widget.enableTap
            ? () => _showFullScreenModal(
                context,
                SlideUpSheetType.postWithComments,
              )
            : null,
        child: Container(
          key: _contentKey,
          width: double.infinity,
          padding: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.showFullContent
                      ? widget.post.content
                      : isLongContent
                      ? '${widget.post.content.substring(0, 200)}...'
                      : widget.post.content,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.5,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                if (isLongContent && !widget.showFullContent)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: GestureDetector(
                      onTap: widget.enableTap
                          ? () => _showFullScreenModal(
                              context,
                              SlideUpSheetType.postWithComments,
                            )
                          : null,
                      child: Text(
                        'Read more',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPostFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 4.0),
      child: Column(
        children: [
          // Reactions and Comments Count
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Reactions count with icon
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      CupertinoIcons.heart_fill,
                      size: 12,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${widget.post.likesCount}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              Text(
                '${widget.post.commentsCount} comments',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const Divider(),
          // Action Buttons
          IntrinsicHeight(
            child: SizedBox(
              height: 40,
              child: Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _selectedReaction = 'Love';
                        });
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(const SnackBar(content: Text('Loved!')));
                      },
                      onLongPress: () async {
                        _showReactionsOverlay(context);
                      },
                      icon: Icon(
                        _selectedReaction == null || _selectedReaction == 'Love'
                            ? CupertinoIcons.heart
                            : _reactions.firstWhere(
                                (r) => r['label'] == _selectedReaction,
                              )['icon'],
                        color:
                            _selectedReaction == null ||
                                _selectedReaction == 'Love'
                            ? Theme.of(context).colorScheme.onSurfaceVariant
                            : _reactions.firstWhere(
                                (r) => r['label'] == _selectedReaction,
                              )['color'],
                      ),
                      label: Text(
                        _selectedReaction ?? 'Love',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const VerticalDivider(
                    width: 1,
                    thickness: 1,
                    indent: 8,
                    endIndent: 8,
                  ),
                  Expanded(
                    child: TextButton.icon(
                      onPressed:
                          widget.onCommentPressed ??
                          () {
                            _showFullScreenModal(
                              context,
                              SlideUpSheetType.comment,
                            );
                          },
                      icon: Icon(
                        CupertinoIcons.chat_bubble,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      label: Text(
                        'Comment',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Facebook-style reactions
  final List<Map<String, dynamic>> _reactions = [
    {
      'icon': CupertinoIcons.hand_thumbsup,
      'label': 'Like',
      'color': Colors.blue,
    },
    {'icon': CupertinoIcons.heart, 'label': 'Love', 'color': Colors.red},
    {'icon': CupertinoIcons.smiley, 'label': 'Haha', 'color': Colors.orange},
    {'icon': CupertinoIcons.bolt, 'label': 'Wow', 'color': Colors.amber},
    {
      'icon': CupertinoIcons.heart_slash,
      'label': 'Sad',
      'color': Colors.purple,
    },
    {
      'icon': CupertinoIcons.flame,
      'label': 'Angry',
      'color': Colors.deepOrange,
    },
  ];

  void _showReactionsOverlay(BuildContext context) {
    if (_reactionsOverlayEntry != null) return;
    final RenderBox cardBox = context.findRenderObject() as RenderBox;
    final Offset cardPosition = cardBox.localToGlobal(Offset.zero);
    final double overlayLeft = cardPosition.dx;
    final double overlayBottom =
        MediaQuery.of(context).size.height -
        (cardPosition.dy + cardBox.size.height - 56); // 56 = footer height
    final double overlayWidth = cardBox.size.width;

    _reactionsOverlayEntry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            // Tap/scroll catcher
            Positioned.fill(
              child: GestureDetector(
                onTap: _removeReactionsOverlay,
                onPanDown: (_) => _removeReactionsOverlay(),
                behavior: HitTestBehavior.opaque,
                child: const SizedBox.expand(),
              ),
            ),
            // Floating reactions bar
            Positioned(
              left: overlayLeft,
              width: overlayWidth,
              bottom: overlayBottom,
              child: Center(
                child: ReactionsBar(
                  reactions: _reactions,
                  selectedReaction: _selectedReaction,
                  onReactionSelected: (label) {
                    setState(() {
                      _selectedReaction = label;
                    });
                    _removeReactionsOverlay();
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('$label selected!')));
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
    Overlay.of(context).insert(_reactionsOverlayEntry!);
  }

  void _removeReactionsOverlay() {
    _reactionsOverlayEntry?.remove();
    _reactionsOverlayEntry = null;
  }

  @override
  void dispose() {
    _removeReactionsOverlay();
    super.dispose();
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Post'),
          content: const Text(
            'Are you sure you want to delete this post? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                if (widget.onDelete != null) {
                  widget.onDelete!();
                }
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isShortContent = widget.post.content.length < 100;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 0.5,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Tap catcher to hide reactions bar when tapping outside
          if (_showReactionsBar)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _showReactionsBar = false),
                behavior: HitTestBehavior.translucent,
                child: const SizedBox.expand(),
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPostHeader(context),
              if (isShortContent) const SizedBox(height: 8),
              _buildPostContent(context),
              if (isShortContent) const SizedBox(height: 8),
              if (widget.showActions) _buildPostFooter(context),
            ],
          ),
        ],
      ),
    );
  }
}
