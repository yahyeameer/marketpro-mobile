import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import 'config.dart';
import 'theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/new_visit_screen.dart';
import 'screens/new_sale_screen.dart';
import 'screens/visit_detail_screen.dart';
import 'screens/sale_detail_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );

  runApp(
    const ProviderScope(
      child: MarketProApp(),
    ),
  );
}

// Theme provider to switch between light and dark
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);

class MarketProApp extends ConsumerWidget {
  const MarketProApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    
    return MaterialApp.router(
      title: 'MarketPro Field Sales Tracker',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/new-visit',
      builder: (context, state) => const NewVisitScreen(),
    ),
    GoRoute(
      path: '/new-sale',
      builder: (context, state) => const NewSaleScreen(),
    ),
    GoRoute(
      path: '/visit-detail',
      builder: (context, state) => VisitDetailScreen(visit: state.extra as Map<String, dynamic>),
    ),
    GoRoute(
      path: '/sale-detail',
      builder: (context, state) => SaleDetailScreen(sale: state.extra as Map<String, dynamic>),
    ),
  ],
);
