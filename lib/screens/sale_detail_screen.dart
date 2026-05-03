import 'package:flutter/material.dart';
import '../theme.dart';

class SaleDetailScreen extends StatelessWidget {
  final Map<String, dynamic> sale;

  const SaleDetailScreen({super.key, required this.sale});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sale Details', style: TextStyle(color: AppTheme.getTextPrimary(context))),
        iconTheme: IconThemeData(color: AppTheme.getTextPrimary(context)),
      ),
      body: Container(
        color: AppTheme.getBackground(context),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _buildDetailCard(
              context,
              'Customer Information',
              Icons.person,
              [
                _buildInfoRow(context, 'Name', sale['customer_name'] ?? 'N/A'),
              ],
            ),
            const SizedBox(height: 24),
            _buildDetailCard(
              context,
              'Transaction Details',
              Icons.receipt_long,
              [
                _buildInfoRow(context, 'Service', sale['service'] ?? 'N/A'),
                _buildInfoRow(context, 'Date', sale['sale_date'] ?? 'N/A'),
                Divider(color: AppTheme.getBorder(context), height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Paid', style: TextStyle(color: AppTheme.getTextSecondary(context), fontSize: 16)),
                    Text(
                      '\$${sale['price'] ?? '0.00'}',
                      style: const TextStyle(
                        color: AppTheme.cyanAccent,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(BuildContext context, String title, IconData icon, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.getBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.cyanAccent),
              const SizedBox(width: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(color: AppTheme.getTextSecondary(context)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: AppTheme.getTextPrimary(context), fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
