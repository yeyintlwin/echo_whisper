import 'package:flutter/material.dart';
import '../main.dart';
import 'settings_screen.dart';
import 'profile_screen.dart';
import 'package:flutter/cupertino.dart';
import 'base_screen.dart';
import '../services/current_user_service.dart';

class MenuScreen extends StatelessWidget {
  final ThemeColorNotifier themeColorNotifier;
  const MenuScreen({super.key, required this.themeColorNotifier});

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      child: ListView(
        padding: const EdgeInsets.only(top: 24, left: 16, right: 16),
        children: [
          // Profile Card
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: EdgeInsets.zero,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfileScreen(
                      userId: CurrentUserService.currentUserId, // Current user
                      isCurrentUser: true,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundImage: NetworkImage(
                        CurrentUserService.currentUserAvatarUrl,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            CurrentUserService.currentUserDisplayName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'View your profile',
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          // Settings and About App Section
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    CupertinoIcons.settings,
                    color: Theme.of(context).colorScheme.primary,
                    size: 28,
                  ),
                  title: const Text(
                    'Settings',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  trailing: Icon(
                    CupertinoIcons.right_chevron,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.6),
                    size: 20,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SettingsScreen(
                          onColorSelected: (color) async {
                            await themeColorNotifier.setColor(color);
                          },
                          currentColor: themeColorNotifier.value,
                        ),
                      ),
                    );
                  },
                ),
                Divider(
                  height: 1,
                  indent: 56,
                  color: Theme.of(
                    context,
                  ).colorScheme.outline.withValues(alpha: 0.2),
                ),
                ListTile(
                  leading: Icon(
                    CupertinoIcons.info,
                    color: Theme.of(context).colorScheme.primary,
                    size: 28,
                  ),
                  title: const Text(
                    'About App',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  trailing: Icon(
                    CupertinoIcons.right_chevron,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.6),
                    size: 20,
                  ),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'EchoWhisper',
                      applicationVersion: '1.0.0',
                      applicationIcon: const FlutterLogo(size: 40),
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 8.0),
                          child: Text(
                            'A modern social app built with Flutter.',
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
