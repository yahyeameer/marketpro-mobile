import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart' as shimmer;
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart' as staggered;
import '../theme.dart';

class SalesListScreen extends StatelessWidget {
  const SalesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      return Center(
        child: Text('Please log in to view sales.', style: TextStyle(color: AppTheme.getTextSecondary(context))),
      );
    }

    final Stream<List<Map<String, dynamic>>> salesStream = Supabase.instance.client
        .from('sales')
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .order('sale_date', ascending: false);

    return Scaffold(
      backgroundColor: AppTheme.getBackground(context),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: salesStream,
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

          final sales = snapshot.data ?? [];

          if (sales.isEmpty) {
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
                          Icons.monetization_on_outlined,
                          size: 80,
                          color: AppTheme.primary.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'No sales recorded yet',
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
                padding: const EdgeInsets.all(16).copyWith(bottom: 100),
                itemCount: sales.length,
                physics: const AlwaysScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final sale = sales[index];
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
                              sale['customer'] ?? 'Unknown Customer',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Service: ${sale['service'] ?? 'N/A'}',
                                    style: TextStyle(color: AppTheme.getTextSecondary(context)),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Date: ${_formatDate(sale['sale_date'])}',
                                    style: TextStyle(color: AppTheme.getTextSecondary(context)),
                                  ),
                                ],
                              ),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '\$${sale['price'] ?? '0'}',
                                  style: const TextStyle(
                                    color: AppTheme.cyanAccent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                            onTap: () {
                              context.push('/sale-detail', extra: sale);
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
    if (str.contains('T')) return str.split('T').first;
    return str.length >= 10 ? str.substring(0, 10) : str;
  }
}
