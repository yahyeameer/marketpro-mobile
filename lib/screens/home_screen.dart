import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';

import 'field_visits_screen.dart';
import 'sales_list_screen.dart';
import 'stats_screen.dart';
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
  bool _isLoading = true;

  final List<Widget> _pages = const [
    FieldVisitsScreen(),
    SalesListScreen(),
    StatsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) context.go('/login');
      return;
    }
    if (mounted) setState(() => _isLoading = false);
  }

  String _getAppBarTitle() {
    switch (_currentIndex) {
      case 0: return 'Field Visits';
      case 1: return 'Sales';
      case 2: return 'Performance';
      case 3: return 'Profile';
      default: return 'MarketPro';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppTheme.cyanAccent)),
      );
    }

    return Scaffold(
      extendBody: true,
      appBar: _currentIndex == 2
          ? null
          : AppBar(
              title: Text(_getAppBarTitle()),
              backgroundColor: AppTheme.getBackground(context).withValues(alpha: 0.7),
              elevation: 0,
              flexibleSpace: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(color: Colors.transparent),
                ),
              ),
            ),
      body: _pages[_currentIndex],
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
        height: 64, width: 64,
        margin: const EdgeInsets.only(top: 32),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: AppTheme.primary.withValues(alpha: 0.4), blurRadius: 20, spreadRadius: 2, offset: const Offset(0, 8)),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () {
            HapticFeedback.mediumImpact();
            _showCreateChooser(context);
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
        notchMargin: 10, elevation: 20,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _buildNavItem(icon: Icons.map_outlined, activeIcon: Icons.map, label: 'Visits', index: 0),
                  _buildNavItem(icon: Icons.monetization_on_outlined, activeIcon: Icons.monetization_on, label: 'Sales', index: 1),
                ],
              ),
              Row(
                children: [
                  _buildNavItem(icon: Icons.bar_chart_outlined, activeIcon: Icons.bar_chart, label: 'Stats', index: 2),
                  _buildNavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile', index: 3),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({required IconData icon, required IconData activeIcon, required String label, required int index}) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? AppTheme.primary : AppTheme.getTextSecondary(context);
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _currentIndex = index);
      },
      splashColor: Colors.transparent, highlightColor: Colors.transparent,
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
              child: Icon(isSelected ? activeIcon : icon, key: ValueKey<bool>(isSelected), color: color, size: 26),
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  /// Shows a chooser popup: Record a Visit or Record a Sale
  void _showCreateChooser(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Create Chooser',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (_, __, ___) => const SizedBox(),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: Curves.easeOutBack.transform(anim1.value),
          child: Opacity(
            opacity: anim1.value,
            child: Dialog(
              backgroundColor: Colors.transparent, elevation: 0,
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppTheme.getSurface(context),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.25), blurRadius: 40, spreadRadius: 8)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header icon
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [AppTheme.primary.withValues(alpha: 0.15), AppTheme.cyanAccent.withValues(alpha: 0.15)]),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add_circle_outline, color: AppTheme.primary, size: 40),
                    ),
                    const SizedBox(height: 20),
                    Text('What would you like to record?',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.getTextPrimary(context), fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text('Choose an action below', style: TextStyle(color: AppTheme.getTextSecondary(context), fontSize: 14)),
                    const SizedBox(height: 28),

                    // Visit button
                    _buildActionButton(
                      context: context,
                      icon: Icons.location_on_rounded,
                      label: 'Record Field Visit',
                      subtitle: 'Log a company visit',
                      color: AppTheme.primary,
                      onTap: () {
                        Navigator.pop(context);
                        _openBottomSheet(context, const NewVisitScreen());
                      },
                    ),
                    const SizedBox(height: 12),

                    // Sale button
                    _buildActionButton(
                      context: context,
                      icon: Icons.monetization_on_rounded,
                      label: 'Record Sale',
                      subtitle: 'Log a new transaction',
                      color: AppTheme.cyanAccent,
                      onTap: () {
                        Navigator.pop(context);
                        _openBottomSheet(context, const NewSaleScreen());
                      },
                    ),
                    const SizedBox(height: 16),

                    // Cancel
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel', style: TextStyle(color: AppTheme.getTextSecondary(context), fontSize: 14)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButton({
    required BuildContext context, required IconData icon, required String label,
    required String subtitle, required Color color, required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () { HapticFeedback.lightImpact(); onTap(); },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: TextStyle(color: AppTheme.getTextPrimary(context), fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: TextStyle(color: AppTheme.getTextSecondary(context), fontSize: 12)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: color, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _openBottomSheet(BuildContext context, Widget screen) {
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
            boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.3), blurRadius: 40, spreadRadius: 5)],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            child: screen,
          ),
        ),
      ),
    );
  }
}
