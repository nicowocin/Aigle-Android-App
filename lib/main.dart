import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login.dart';
import 'screens/home.dart';
import 'screens/add.dart';
import 'screens/inventory.dart';
import 'screens/notifications.dart';
import 'screens/profile.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url:
        'https://xqcvwnimuldnehgciivo.supabase.co', // replace with your Supabase URL
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhxY3Z3bmltdWxkbmVoZ2NpaXZvIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc1NjE0ODg5NCwiZXhwIjoyMDcxNzI0ODk0fQ.yPAQdjX7dNKaoe6AzVqh6YGCJxj0OSULO9q45lm6Gjg', // replace with your anon key
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(               
      title: 'Aigle',             
      debugShowCheckedModeBanner: false,
      theme: ThemeData(                            
        scrollbarTheme: ScrollbarThemeData(
          thumbColor: WidgetStateProperty.all(const Color(0xFF1E3D34)),
          trackColor: WidgetStateProperty.all(Colors.teal.shade100),
          thickness: WidgetStateProperty.all(8),
          radius: const Radius.circular(4),
        ),
      ),
      home: RootPage(),
    );
  }
}

/// Decides whether to show Login or the Main app
class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  bool _isLoggedIn = false;
  String _loggedInUsername = '';


  void _login(String username) {
  setState(() {
    _isLoggedIn = true;
    _loggedInUsername = username;
  });
}
  void _logout() => setState(() => _isLoggedIn = false);

  @override
  Widget build(BuildContext context) {
    if (!_isLoggedIn) {
      return LoginPage(onLogin: _login);
    }
    return MainScreen(
    onLogout: _logout,
    username: _loggedInUsername,
    );
  }
}

class MainScreen extends StatefulWidget {
  final VoidCallback onLogout;
  final String username;

  const MainScreen({
    super.key,
    required this.onLogout,
    required this.username,
  });

  static _MainScreenState? of(BuildContext context) {
    return context.findAncestorStateOfType<_MainScreenState>();
  }

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  int _notificationCount = 0;
  late AnimationController _badgeController;
  late Animation<double> _badgeOpacity;


  late final List<Widget> _screens;

  @override
void initState() {
  super.initState();

  _screens = [
    const HomeScreen(),
    const Inventory(),
    const NotificationsScreen(),
    ProfileScreen(onLogout: widget.onLogout, username: widget.username),
  ];

  _badgeController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  _badgeOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(_badgeController);

  WidgetsBinding.instance.addPostFrameCallback((_) {
  fetchNotificationCount();
});
}

Future<void> fetchNotificationCount() async {
  final response = await Supabase.instance.client
      .from('alerts')
      .select('alert_id')
      .eq('status', 'active');

  final count = response.length;

  setState(() {
    _notificationCount = count;
  });

  if (count == 0) {
    _badgeController.stop();
  } else {
    _badgeController.repeat(reverse: true);
  }
}


  void _onItemTapped(int index) {setState(() { _selectedIndex = index;});
    fetchNotificationCount();
  }

  Widget _buildNavItem({required IconData icon, required String label, required int index}) {
  final isSelected = _selectedIndex == index;
  return GestureDetector(
    onTap: () => _onItemTapped(index),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        (index == 2 && _notificationCount > 0)
  ? Stack(
      children: [
        Icon(
          icon,
          color: isSelected ? const Color.fromARGB(255, 241, 195, 55) : Colors.white,
        ),
        Positioned(
          right: 0,
          top: 0,
          child: FadeTransition(
            opacity: _badgeOpacity,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                '$_notificationCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
    )
  : Icon(
      icon,
      color: isSelected ? const Color.fromARGB(255, 241, 195, 55) : Colors.white,
    ),
        if (!isSelected)
          Text(
            label,
            style: const TextStyle(fontFamily: 'monospace', color: Colors.white, fontSize: 12),
          ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF648453),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: BottomAppBar(
          color: Colors.transparent,
          elevation: 0,
          child: SizedBox(
            height: 70,
            child: Row(
  mainAxisAlignment: MainAxisAlignment.spaceAround,
  children: <Widget>[
    _buildNavItem(icon: Icons.home, label: 'Home', index: 0),
    _buildNavItem(icon: Icons.inventory_2, label: 'Inventory', index: 1),
    _buildNavItem(icon: Icons.notifications, label: 'Notifications', index: 2),
    _buildNavItem(icon: Icons.person, label: 'Profile', index: 3),
  ],
),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
  backgroundColor: const Color(0xFFEFD776),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddScreen()),
    ).then((result) {
      if (result == 'goHome') {
        setState(() {
          _selectedIndex = 0; // Switch to Home tab
        });
      }
    });
  },
  child: const Icon(Icons.add, color: Color(0xFF648453)),
  ),
  floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

    @override
  void dispose() {
    _badgeController.dispose();
    super.dispose();
  }
}
