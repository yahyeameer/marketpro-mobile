import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';

import 'field_visits_screen.dart';
import 'sales_list_screen.dart';
import 'stats_screen.dart';
import 'report_screen.dart';
import 'profile_screen.dart';
import 'new_visit_screen.dart';
import 'new_sale_screen.dart';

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
      extendBody: true,
      // We conditionally hide the app bar for screens that have their own immersive UI
      appBar: (_currentIndex == 1 || _currentIndex == 2) 
        ? null 
        : AppBar(
            title: Text(_getAppBarTitle(isMarketer)),
            backgroundColor: AppTheme.getBackground(context).withValues(alpha: 0.7),
            elevation: 0,
            flexibleSpace: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
      body: pages[_currentIndex],
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
        height: 64,
        width: 64,
        margin: const EdgeInsets.only(top: 32), // push it slightly up if needed
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withValues(alpha: 0.4),
              blurRadius: 20,
              spreadRadius: 2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () {
            HapticFeedback.mediumImpact();
            _showActionPopup(context, isMarketer);
          },
          backgroundColor: AppTheme.primary,
          elevation: 0,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, color: Colors.white, size: 32),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: AppTheme.getSurface(context),
        shape: const CircularNotchedRectangle(),
        notchMargin: 10,
        elevation: 20,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildNavItem(
                    icon: isMarketer ? Icons.map_outlined : Icons.monetization_on_outlined,
                    activeIcon: isMarketer ? Icons.map : Icons.monetization_on,
                    label: isMarketer ? 'Visits' : 'Sales',
                    index: 0,
                  ),
                  const SizedBox(width: 16),
                  _buildNavItem(
                    icon: Icons.bar_chart_outlined,
                    activeIcon: Icons.bar_chart,
                    label: 'Stats',
                    index: 1,
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildNavItem(
                    icon: Icons.pie_chart_outline,
                    activeIcon: Icons.pie_chart,
                    label: 'Reports',
                    index: 2,
                  ),
                  const SizedBox(width: 16),
                  _buildNavItem(
                    icon: Icons.person_outline,
                    activeIcon: Icons.person,
                    label: 'Profile',
                    index: 3,
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
  }) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? AppTheme.primary : AppTheme.getTextSecondary(context);
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _currentIndex = index);
      },
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
              child: Icon(
                isSelected ? activeIcon : icon,
                key: ValueKey<bool>(isSelected),
                color: color,
                size: 26,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showActionPopup(BuildContext context, bool isMarketer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.9,
          decoration: BoxDecoration(
            color: AppTheme.getBackground(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withValues(alpha: 0.3),
                blurRadius: 40,
                spreadRadius: 5,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            child: isMarketer ? const NewVisitScreen() : const NewSaleScreen(),
          ),
        ),
      ),
    );
  }
}
