import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../routes/app_routes.dart';
import '../../services/supabase_service.dart';
import '../gallery/gallery_screen.dart';
import '../designs/my_designs_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  final _pages = const [GalleryScreen(), MyDesignsScreen(), SettingsScreen()];
  final _titles = const ['Templates', 'My Designs', 'Settings'];

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.mode == ThemeMode.dark;
    final isLoggedIn = SupabaseService.isLoggedIn;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggle(!isDark),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.search),
          ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            tooltip: 'Profile / My Account',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.profile),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF00897B)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(Icons.emoji_emotions, size: 44, color: Colors.white),
                  const SizedBox(height: 8),
                  const Text('Meme & Post Designer',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(
                    isLoggedIn ? (SupabaseService.currentUser?.email ?? 'Logged In') : 'Guest Mode',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            _item(context, Icons.account_circle, 'Profile / Account', AppRoutes.profile),
            _item(context, Icons.login, 'Login / Sign Up', AppRoutes.auth),
            const Divider(),
            _item(context, Icons.category, 'Categories', AppRoutes.categories),
            _item(context, Icons.emoji_emotions, 'Stickers', AppRoutes.stickers),
            _item(context, Icons.folder, 'My Designs', AppRoutes.myDesigns),
            _item(context, Icons.favorite, 'Favorites', AppRoutes.favorites),
            _item(context, Icons.search, 'Search', AppRoutes.search),
            _item(context, Icons.info, 'About', AppRoutes.about),
          ],
        ),
      ),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: 'Templates'),
          BottomNavigationBarItem(icon: Icon(Icons.folder), label: 'My Designs'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, IconData icon, String title, String route) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        Navigator.pushNamed(context, route);
      },
    );
  }
}
