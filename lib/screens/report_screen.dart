import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<Map<String, dynamic>> _reportData = [
    {'title': 'Weekly Conversion', 'value': '48%', 'status': 'Up 12%', 'icon': Icons.trending_up, 'color': Colors.greenAccent},
    {'title': 'Pending Follow-ups', 'value': '14', 'status': 'Requires Action', 'icon': Icons.pending_actions, 'color': AppTheme.error},
    {'title': 'Active Deals', 'value': '8', 'status': 'On Track', 'icon': Icons.handshake, 'color': AppTheme.cyanAccent},
    {'title': 'Completed Visits', 'value': '42', 'status': 'Target Met', 'icon': Icons.check_circle_outline, 'color': AppTheme.primary},
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeIn);
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildStatusCard(BuildContext context, Map<String, dynamic> data, int index) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - _animationController.value)),
          child: Opacity(opacity: _animationController.value, child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.getSurface(context).withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: data['color'].withValues(alpha: 0.3)),
          boxShadow: [BoxShadow(color: data['color'].withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: data['color'].withValues(alpha: 0.15), shape: BoxShape.circle),
              child: Icon(data['icon'], color: data['color'], size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['title'], style: TextStyle(color: AppTheme.getTextSecondary(context), fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(data['value'], style: TextStyle(color: AppTheme.getTextPrimary(context), fontSize: 24, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: data['color'].withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                        child: Text(data['status'], style: TextStyle(color: data['color'], fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircularProgress(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.getSurface(context).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.getBorder(context)),
      ),
      child: Column(
        children: [
          Text('Monthly Target Progress', style: TextStyle(color: AppTheme.getTextSecondary(context), fontSize: 16)),
          const SizedBox(height: 24),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 150,
                height: 150,
                child: AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return CircularProgressIndicator(
                      value: 0.78 * _animationController.value,
                      strokeWidth: 12,
                      backgroundColor: AppTheme.getBackground(context),
                      color: AppTheme.cyanAccent,
                      strokeCap: StrokeCap.round,
                    );
                  },
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('78%', style: TextStyle(color: AppTheme.getTextPrimary(context), fontSize: 36, fontWeight: FontWeight.bold)),
                  Text('Achieved', style: TextStyle(color: AppTheme.cyanAccent.withValues(alpha: 0.8), fontSize: 14)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackground(context),
      body: Stack(
        children: [
          Positioned(
            top: 100, right: -50,
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) => Transform.scale(scale: 0.8 + (_animationController.value * 0.2), child: Container(width: 250, height: 250, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.primary))),
            ),
          ),
          Positioned(
            bottom: 50, left: -100,
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) => Transform.translate(offset: Offset(0, 50 * (1 - _animationController.value)), child: Container(width: 200, height: 200, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.cyanAccent))),
            ),
          ),
          BackdropFilter(filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100), child: Container(color: AppTheme.getBackground(context).withValues(alpha: 0.7))),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                children: [
                  Text('Reports & Dashboard', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28)),
                  const SizedBox(height: 8),
                  Text('Real-time overview of your performance status.', style: TextStyle(color: AppTheme.getTextSecondary(context), fontSize: 16)),
                  const SizedBox(height: 32),
                  _buildCircularProgress(context),
                  const SizedBox(height: 32),
                  Text('Current Status', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20)),
                  const SizedBox(height: 16),
                  ..._reportData.asMap().entries.map((entry) => _buildStatusCard(context, entry.value, entry.key)),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
