import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';

import 'field_visits_screen.dart';
import 'sales_list_screen.dart';
import 'stats_screen.dart';
import 'report_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String? _userRole;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
  }

  Future<void> _fetchUserRole() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        // BYPASS LOGIN: Hardcode role for testing
        if (mounted) {
          setState(() {
            _userRole = 'field_marketer'; // Change to 'sales_agent' to view the other UI
            _isLoading = false;
          });
        }
        return;
      }

      final data = await Supabase.instance.client
          .from('users')
          .select('role')
          .eq('id', user.id)
          .single();

      if (mounted) {
        setState(() {
          _userRole = data['role'] as String?;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load user role: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _signOut() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) {
      context.go('/login');
    }
  }

  String _getAppBarTitle(bool isMarketer) {
    switch (_currentIndex) {
      case 0:
        return isMarketer ? 'My Visits' : 'My Sales';
      case 1:
        return 'Performance';
      case 2:
        return 'Reports';
      case 3:
        return 'Profile';
      default:
        return 'MarketPro';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.cyanAccent),
        ),
      );
    }

    if (_userRole == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Could not determine user role.'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _signOut,
                child: const Text('Sign Out'),
              )
            ],
          ),
        ),
      );
    }

    final isMarketer = _userRole == 'field_marketer';
    
    final List<Widget> pages = isMarketer
        ? [const FieldVisitsScreen(), const StatsScreen(), const ReportScreen(), const ProfileScreen()]
        : [const SalesListScreen(), const StatsScreen(), const ReportScreen(), const ProfileScreen()];

    return Scaffold(
      // We conditionally hide the app bar for screens that have their own immersive UI
      appBar: (_currentIndex == 1 || _currentIndex == 2) 
        ? null 
        : AppBar(
            title: Text(_getAppBarTitle(isMarketer)),
          ),
      body: pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: [
            BottomNavigationBarItem(
              icon: Icon(isMarketer ? Icons.map_outlined : Icons.monetization_on_outlined),
              activeIcon: Icon(isMarketer ? Icons.map : Icons.monetization_on),
              label: isMarketer ? 'Visits' : 'Sales',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart),
              label: 'Stats',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.pie_chart_outline),
              activeIcon: Icon(Icons.pie_chart),
              label: 'Reports',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
