import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';

class SalesListScreen extends StatelessWidget {
  const SalesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    final Stream<List<Map<String, dynamic>>> salesStream = user == null
        ? Stream.value([
            {
              'customer_name': 'Acme Corp',
              'service': 'Premium Subscription',
              'price': 499.99,
              'sale_date': '2026-05-02',
            },
            {
              'customer_name': 'Beta Tech',
              'service': 'Setup & Onboarding',
              'price': 150.00,
              'sale_date': '2026-05-01',
            },
            {
              'customer_name': 'Charlie Solutions',
              'service': 'Basic Plan',
              'price': 99.99,
              'sale_date': '2026-04-28',
            }
          ]) // BYPASS LOGIN: Return empty stream
        : Supabase.instance.client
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

          final sales = snapshot.data ?? [];

          if (sales.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.monetization_on_outlined,
                    size: 64,
                    color: AppTheme.textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No sales recorded yet',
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
            itemCount: sales.length,
            itemBuilder: (context, index) {
              final sale = sales[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  title: Text(
                    sale['customer_name'] ?? 'Unknown Customer',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Service: ${sale['service'] ?? 'N/A'}'),
                        const SizedBox(height: 4),
                        Text('Date: ${sale['sale_date'] ?? 'N/A'}'),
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
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  onTap: () {
                    context.push('/sale-detail', extra: sale);
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/new-sale');
        },
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
