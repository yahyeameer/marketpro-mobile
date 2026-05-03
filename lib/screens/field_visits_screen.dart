import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';

class FieldVisitsScreen extends StatelessWidget {
  const FieldVisitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    final Stream<List<Map<String, dynamic>>> visitsStream = user == null
        ? Stream.value([
            {
              'company_name': 'TechCorp Solutions',
              'contact_person': 'Alice Smith',
              'phone': '+1 234 567 8900',
              'email': 'alice@techcorp.com',
              'visit_date': '2026-05-03',
              'status': 'completed',
              'notes': 'Discussed enterprise package. Highly interested.',
            },
            {
              'company_name': 'Global Logistics',
              'contact_person': 'Bob Jones',
              'phone': '+1 987 654 3210',
              'email': 'bob@globallogistics.com',
              'visit_date': '2026-05-05',
              'status': 'scheduled',
              'notes': 'Follow up on the pricing proposal sent last week.',
            },
            {
              'company_name': 'Startup Hub',
              'contact_person': 'Charlie Davis',
              'phone': '+1 555 123 4567',
              'email': 'charlie@startuphub.io',
              'visit_date': '2026-05-01',
              'status': 'cancelled',
              'notes': 'Client rescheduled for next month.',
            }
          ]) // BYPASS LOGIN: Return dummy stream
        : Supabase.instance.client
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
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.cyanAccent),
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
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.assignment_outlined,
                    size: 64,
                    color: AppTheme.textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No visits recorded yet',
                    style: TextStyle(
                      color: AppTheme.getTextSecondary(context).withValues(alpha: 0.8),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: visits.length,
            itemBuilder: (context, index) {
              final visit = visits[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  title: Text(
                    visit['company_name'] ?? 'Unknown Company',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Date: ${visit['visit_date'] ?? 'N/A'}'),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(visit['status']).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _getStatusColor(visit['status']).withOpacity(0.5),
                                ),
                              ),
                              child: Text(
                                (visit['status'] ?? 'Unknown').toString().toUpperCase(),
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
                  trailing: const Icon(Icons.chevron_right, color: AppTheme.cyanAccent),
                  onTap: () {
                    context.push('/visit-detail', extra: visit);
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/new-visit');
        },
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
        return Colors.greenAccent;
      case 'scheduled':
        return AppTheme.cyanAccent;
      case 'cancelled':
        return AppTheme.error;
      default:
        return AppTheme.textSecondary;
    }
  }
}
