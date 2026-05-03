import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  String _role = '';
  int _visitsCount = 0;
  int _salesCount = 0;
  double _totalRevenue = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        if (mounted) {
          setState(() {
            _role = 'field_marketer'; 
            _visitsCount = 42;
            _salesCount = 18;
            _totalRevenue = 12450.50;
            _isLoading = false;
          });
        }
        return;
      }
      final userData = await Supabase.instance.client.from('users').select('role').eq('id', user.id).single();
      _role = userData['role'] as String;

      if (_role == 'field_marketer') {
        final visitsResponse = await Supabase.instance.client.from('field_visits').select('id').eq('user_id', user.id).count(CountOption.exact);
        _visitsCount = visitsResponse.count;
      } else if (_role == 'sales_agent') {
        final salesResponse = await Supabase.instance.client.from('sales').select('id').eq('user_id', user.id).count(CountOption.exact);
        _salesCount = salesResponse.count;

        final revenueResponse = await Supabase.instance.client.from('sales').select('price').eq('user_id', user.id);
        double total = 0;
        for (var row in (revenueResponse as List)) {
          total += (row['price'] as num).toDouble();
        }
        _totalRevenue = total;
      }
      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildStatCard(BuildContext context, {required String title, required String value, required IconData icon, required Color color, required double progress}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.getSurface(context).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.getBorder(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              Text(title, style: TextStyle(color: AppTheme.getTextSecondary(context), fontSize: 16, fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 24),
          Text(value, style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppTheme.getTextPrimary(context), letterSpacing: -1)),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppTheme.getBackground(context),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 12),
          Text('${(progress * 100).toInt()}% of monthly goal', style: TextStyle(color: AppTheme.getTextSecondary(context).withValues(alpha: 0.8), fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator(color: AppTheme.cyanAccent));

    return Scaffold(
      backgroundColor: AppTheme.getBackground(context),
      body: Stack(
        children: [
          Positioned(top: 50, left: -100, child: Container(width: 300, height: 300, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.primary))),
          Positioned(bottom: 100, right: -50, child: Container(width: 200, height: 200, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.cyanAccent))),
          BackdropFilter(filter: ImageFilter.blur(sigmaX: 120, sigmaY: 120), child: Container(color: AppTheme.getBackground(context).withValues(alpha: 0.7))),

          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text('My Performance', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28)),
                const SizedBox(height: 32),
                if (_role == 'field_marketer') ...[
                  _buildStatCard(context, title: 'Total Visits', value: _visitsCount.toString(), icon: Icons.map_outlined, color: AppTheme.cyanAccent, progress: 0.75),
                  const SizedBox(height: 16),
                  _buildStatCard(context, title: 'Conversion Rate', value: '24%', icon: Icons.show_chart, color: AppTheme.primary, progress: 0.45),
                ] else if (_role == 'sales_agent') ...[
                  _buildStatCard(context, title: 'Total Sales', value: _salesCount.toString(), icon: Icons.shopping_bag_outlined, color: AppTheme.cyanAccent, progress: 0.82),
                  const SizedBox(height: 16),
                  _buildStatCard(context, title: 'Total Revenue', value: '\$${_totalRevenue.toStringAsFixed(2)}', icon: Icons.attach_money, color: AppTheme.primary, progress: 0.65),
                ],
                const SizedBox(height: 40),
                Text('Weekly Activity', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.getSurface(context).withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.getBorder(context)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildBarChartColumn(context, 'Mon', 40),
                      _buildBarChartColumn(context, 'Tue', 80),
                      _buildBarChartColumn(context, 'Wed', 60),
                      _buildBarChartColumn(context, 'Thu', 100),
                      _buildBarChartColumn(context, 'Fri', 50),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChartColumn(BuildContext context, String day, double height) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 12,
          height: height,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppTheme.cyanAccent, AppTheme.primary], begin: Alignment.bottomCenter, end: Alignment.topCenter),
            borderRadius: BorderRadius.circular(6),
            boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.5), blurRadius: 8, offset: const Offset(0, 4))],
          ),
        ),
        const SizedBox(height: 12),
        Text(day, style: TextStyle(color: AppTheme.getTextSecondary(context).withValues(alpha: 0.8), fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
