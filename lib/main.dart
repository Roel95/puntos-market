// main.dart - Punto de entrada principal
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/rewards_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/profile_screen.dart';
import 'supabase_config.dart';
import 'services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint('Error loading .env file: $e');
    // Fallback to hardcoded values for development
    debugPrint('Using fallback configuration');
  }

  // Verify Supabase configuration
  if (SupabaseConfig.url.isEmpty || SupabaseConfig.anonKey.isEmpty) {
    debugPrint('ERROR: Supabase configuration is missing!');
    debugPrint('URL: ${SupabaseConfig.url}');
    debugPrint('AnonKey: ${SupabaseConfig.anonKey.isEmpty ? 'EMPTY' : 'SET'}');
    return;
  }

  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );
  runApp(const PuntosMarketApp());
}

final supabase = Supabase.instance.client;

class PuntosMarketApp extends StatelessWidget {
  const PuntosMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PUNTOS MARKET',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFE8F5E9),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFFF6B35),
          secondary: Color(0xFFE63946),
          surface: Color(0xFFFFFFFF),
        ),
        textTheme: GoogleFonts.outfitTextTheme(
          ThemeData.light().textTheme,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFFFFFFFF),
          selectedItemColor: Color(0xFFFF6B35),
          unselectedItemColor: Color(0xFF9E9E9E),
          elevation: 8,
        ),
      ),
      home: const AppWrapper(),
    );
  }
}

class AppWrapper extends StatefulWidget {
  const AppWrapper({super.key});

  @override
  State<AppWrapper> createState() => _AppWrapperState();
}

class _AppWrapperState extends State<AppWrapper> {
  int _currentTab = 0;
  double _balance = 0;
  int _userPoints = 0;
  bool _loadingProfile = true;
  String? _userAvatarUrl;
  final _supabaseService = SupabaseService();

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final session = supabase.auth.currentSession;
    if (session != null) {
      await _loadProfile(session.user.id);
    } else {
      setState(() => _loadingProfile = false);
    }
  }

  Future<void> _loadProfile(String uid) async {
    setState(() => _loadingProfile = true);
    try {
      final profile = await _supabaseService.getProfile(uid);
      if (profile != null) {
        setState(() {
          _balance = (profile['balance'] as num).toDouble();
          _userPoints = profile['points'] as int;
          _userAvatarUrl = profile['avatar_url'] as String?;
        });
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    } finally {
      setState(() => _loadingProfile = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = supabase.auth.currentSession;

    if (_loadingProfile) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (session == null) {
      return AuthScreen(onLogin: (profile) {
        _loadProfile(profile['id']);
      });
    }

    final screens = [
      HomeScreen(
        balance: _balance,
        userPoints: _userPoints,
        userAvatarUrl: _userAvatarUrl,
        onBalanceUpdate: (b, p) => setState(() {
          _balance = b;
          _userPoints = p;
        }),
        onNavigateToProfile: () => setState(() => _currentTab = 3),
      ),
      RewardsScreen(
        userPoints: _userPoints,
        onPointsUpdate: (p) => setState(() => _userPoints = p),
      ),
      const OrdersScreen(),
      ProfileScreen(
        balance: _balance,
        userPoints: _userPoints,
        onBalanceUpdate: (b, p) => setState(() {
          _balance = b;
          _userPoints = p;
        }),
        onSignOut: () async {
          await supabase.auth.signOut();
          // Force rebuild to show AuthScreen
          setState(() {
            _currentTab = 0;
          });
        },
      ),
    ];

    return Scaffold(
      body: screens[_currentTab],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF1F1F1F))),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentTab,
          onTap: (i) => setState(() => _currentTab = i),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Inicio'),
            BottomNavigationBarItem(
                icon: Icon(Icons.star_outline),
                activeIcon: Icon(Icons.star),
                label: 'Puntos'),
            BottomNavigationBarItem(
                icon: Icon(Icons.shopping_bag_outlined),
                activeIcon: Icon(Icons.shopping_bag),
                label: 'Pedidos'),
            BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Perfil'),
          ],
        ),
      ),
    );
  }
}
