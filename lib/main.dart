import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';
import 'screens/notification_screen.dart';
import 'screens/menu_screen.dart';
import 'screens/settings_screen.dart';
import 'widgets/slide_up_sheet/slide_up_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'services/data_service.dart';

extension CustomColors on ThemeData {
  Color get iconAccentColor => const Color(0xFF4285F4); // Modern blue
}

const _themeColorKey = 'theme_color';

class ThemeColorNotifier extends ValueNotifier<Color> {
  ThemeColorNotifier(super.value);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final colorValue = prefs.getInt(_themeColorKey);
    if (colorValue != null) value = Color(colorValue);
  }

  Future<void> setColor(Color color) async {
    value = color;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeColorKey, color.toARGB32());
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final themeColorNotifier = ThemeColorNotifier(Colors.orange);
  await themeColorNotifier.load();

  // Initialize data service
  await DataService.initialize();

  runApp(MyApp(themeColorNotifier: themeColorNotifier));
}

class MyApp extends StatelessWidget {
  final ThemeColorNotifier themeColorNotifier;
  const MyApp({super.key, required this.themeColorNotifier});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Color>(
      valueListenable: themeColorNotifier,
      builder: (context, color, _) {
        return CupertinoTheme(
          data: CupertinoThemeData(
            primaryColor: color,
            scaffoldBackgroundColor: Colors.white,
          ),
          child: MaterialApp(
            title: 'EchoWhisper',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: color,
                brightness: Brightness.light,
              ),
              useMaterial3: true,
              inputDecorationTheme: const InputDecorationTheme(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                isDense: true,
              ),
            ),
            home: MyHomePage(themeColorNotifier: themeColorNotifier),
          ),
        );
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  final ThemeColorNotifier themeColorNotifier;
  const MyHomePage({super.key, required this.themeColorNotifier});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  List<Widget> get _screens => [
    const HomeScreen(),
    const NotificationScreen(),
    MenuScreen(themeColorNotifier: widget.themeColorNotifier),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
    );
  }

  void _onPageChanged(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _openSettings(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsScreen(
          currentColor: widget.themeColorNotifier.value,
          onColorSelected: (color) async {
            await widget.themeColorNotifier.setColor(color);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        titleSpacing: 0,
        title: Row(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Image.asset('assets/app_icon.png'),
              ),
            ),
            const Text(
              'EchoWhisper',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          if (_selectedIndex == 0)
            IconButton(
              icon: Icon(
                CupertinoIcons.add,
                color: Theme.of(context).colorScheme.onPrimary,
                size: 32,
              ),
              tooltip: 'Add Post',
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  builder: (context) =>
                      const SlideUpSheet(type: SlideUpSheetType.newPost),
                );
              },
            ),
          if (_selectedIndex == 2)
            IconButton(
              icon: Icon(
                CupertinoIcons.settings,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
              tooltip: 'Settings',
              onPressed: () => _openSettings(context),
            ),
        ],
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        physics: const BouncingScrollPhysics(),
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.bell),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.line_horizontal_3),
            label: 'Menu',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
