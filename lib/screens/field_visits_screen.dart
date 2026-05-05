import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart' as shimmer;
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart' as staggered;
import '../theme.dart';

class FieldVisitsScreen extends StatelessWidget {
  const FieldVisitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      return Center(
        child: Text('Please log in to view visits.', style: TextStyle(color: AppTheme.getTextSecondary(context))),
      );
    }

    final Stream<List<Map<String, dynamic>>> visitsStream = Supabase.instance.client
        .from('field_visits')
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .order('visit_date', ascending: false);

    return Scaffold(
      backgroundColor: AppTheme.getBackground(context),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: visitsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 6,
              itemBuilder: (context, index) {
                return shimmer.Shimmer.fromColors(
                  baseColor: AppTheme.isDark(context) ? Colors.grey[800]! : Colors.grey[300]!,
                  highlightColor: AppTheme.isDark(context) ? Colors.grey[700]! : Colors.grey[100]!,
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      height: 80,
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                );
              },
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: AppTheme.error),
              ),
            );
          }

          final visits = snapshot.data ?? [];

          if (visits.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async {
                await Future.delayed(const Duration(seconds: 1));
              },
              color: AppTheme.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.7,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.assignment_outlined,
                          size: 80,
                          color: AppTheme.primary.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'No visits recorded yet',
                        style: TextStyle(
                          color: AppTheme.getTextPrimary(context),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pull to refresh or tap + to add one.',
                        style: TextStyle(
                          color: AppTheme.getTextSecondary(context),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await Future.delayed(const Duration(seconds: 1));
            },
            color: AppTheme.primary,
            child: staggered.AnimationLimiter(
              child: ListView.builder(
                padding: const EdgeInsets.all(16).copyWith(bottom: 100), // padding for FAB
                itemCount: visits.length,
                physics: const AlwaysScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final visit = visits[index];
                  return staggered.AnimationConfiguration.staggeredList(
                    position: index,
                    duration: const Duration(milliseconds: 375),
                    child: staggered.SlideAnimation(
                      verticalOffset: 50.0,
                      child: staggered.FadeInAnimation(
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            title: Text(
                              visit['company'] ?? 'Unknown Company',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Contact: ${visit['contact'] ?? 'N/A'}',
                                    style: TextStyle(color: AppTheme.getTextSecondary(context)),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Date: ${_formatDate(visit['visit_date'])}',
                                    style: TextStyle(color: AppTheme.getTextSecondary(context)),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: _getStatusColor(visit['status']).withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: _getStatusColor(visit['status']).withValues(alpha: 0.5),
                                          ),
                                        ),
                                        child: Text(
                                          _formatStatus(visit['status']),
                                          style: TextStyle(
                                            color: _getStatusColor(visit['status']),
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.getBackground(context),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.arrow_forward_ios, color: AppTheme.cyanAccent, size: 16),
                            ),
                            onTap: () {
                              context.push('/visit-detail', extra: visit);
                            },
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    final str = date.toString();
    // Handle ISO timestamp — show only the date part
    if (str.contains('T')) return str.split('T').first;
    return str.length >= 10 ? str.substring(0, 10) : str;
  }

  String _formatStatus(String? status) {
    if (status == null) return 'UNKNOWN';
    return status.replaceAll('_', ' ').toUpperCase();
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'interested':
        return Colors.greenAccent;
      case 'follow_up':
        return AppTheme.cyanAccent;
      case 'not_interested':
        return AppTheme.error;
      default:
        return AppTheme.textSecondaryLight;
    }
  }
}
