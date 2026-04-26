import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'providers/music_provider.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/link_import_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/videos_screen.dart';
import 'theme.dart';

void main() async {
  print("STARTING MAIN");
  WidgetsFlutterBinding.ensureInitialized();
  print("FLUTTER BINDINGS INITIALIZED");
  
  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.manash.maxplayer.channel.audio',
      androidNotificationChannelName: 'Audio Playback',
      androidNotificationOngoing: true,
    );
    print("JUST AUDIO INITED");
  } catch (e) {
    print("JUST AUDIO ERROR: $e");
  }

  print("CALLING RUNAPP");
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MusicProvider()),
      ],
      child: const ResonanceApp(),
    ),
  );
}

class ResonanceApp extends StatelessWidget {
  const ResonanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(
          393, 852), // Default standard mobile size (iPhone 14/15 size)
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'MAX player',
          theme: AppTheme.theme, // Applied the new premium Dark/Red/Blue theme
          home: const MainScreen(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const LibraryScreen(),
    const LinkImportScreen(),
    const VideosScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Required for floating transparent nav bar
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
        decoration: BoxDecoration(
          color: AppTheme.surface.withOpacity(0.9),
          borderRadius: BorderRadius.circular(30),
          boxShadow: AppTheme.softShadows,
          border: Border.all(color: Colors.white.withOpacity(0.05), width: 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            type: BottomNavigationBarType.fixed,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            backgroundColor: Colors.transparent, // Required for clip
            elevation: 0,
            showSelectedLabels: true,
            showUnselectedLabels: false,
            selectedItemColor: AppTheme.primary,
            unselectedItemColor: AppTheme.textSecondary,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.explore),
                activeIcon: Icon(Icons.explore, size: 28),
                label: 'Discover',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.library_music),
                activeIcon: Icon(Icons.library_music, size: 28),
                label: 'Library',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.download),
                activeIcon: Icon(Icons.download, size: 28),
                label: 'Add',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.video_library),
                activeIcon: Icon(Icons.video_library, size: 28),
                label: 'Videos',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings),
                activeIcon: Icon(Icons.settings, size: 28),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          "$title Screen Coming Soon",
          style: const TextStyle(fontSize: 18, color: Colors.grey),
        ),
      ),
    );
  }
}
