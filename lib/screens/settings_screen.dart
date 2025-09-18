import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'base_screen.dart';

class SettingsScreen extends StatelessWidget {
  final ValueChanged<Color> onColorSelected;
  final Color currentColor;
  const SettingsScreen({
    super.key,
    required this.onColorSelected,
    required this.currentColor,
  });

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      appBar: AppBar(title: const Text('Settings')),
      child: ListView(
        children: [
          ListTile(
            leading: const Icon(CupertinoIcons.paintbrush),
            title: const Text('Change Theme Color'),
            trailing: CircleAvatar(backgroundColor: currentColor, radius: 14),
            onTap: () {
              final colors = [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.secondary,
                Theme.of(context).colorScheme.tertiary,
                Colors.purple,
                Colors.red,
                Colors.teal,
                Colors.yellow,
                Colors.pink,
                Colors.cyan,
                Colors.indigo,
                Colors.brown,
                Colors.grey,
              ];
              Color selectedColor =
                  currentColor; // <-- Move here, outside builder
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: const Text('Choose Theme Color'),
                    content: StatefulBuilder(
                      builder: (context, setState) => SizedBox(
                        width: double.maxFinite,
                        height: 320,
                        child: GridView.count(
                          crossAxisCount: 3,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 2,
                          crossAxisSpacing: 2,
                          children: colors.map((color) {
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedColor = color;
                                });
                              },
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    backgroundColor: color,
                                    radius: 22,
                                    child: selectedColor == color
                                        ? Icon(
                                            CupertinoIcons.check_mark,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onPrimary,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(height: 6),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context, rootNavigator: true).pop();
                        },
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          onColorSelected(selectedColor);
                          Navigator.of(context, rootNavigator: true).pop();
                        },
                        child: const Text('OK'),
                      ),
                    ],
                  );
                },
              );
            },
          ),
          ListTile(
            leading: const Icon(CupertinoIcons.globe),
            title: const Text('Change Language'),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Change Language'),
                  content: const Text('Language selection coming soon!'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
