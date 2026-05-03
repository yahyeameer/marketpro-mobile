import 'package:flutter/material.dart';
import '../theme.dart';

class VisitDetailScreen extends StatelessWidget {
  final Map<String, dynamic> visit;

  const VisitDetailScreen({super.key, required this.visit});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Visit Details', style: TextStyle(color: AppTheme.getTextPrimary(context))),
        iconTheme: IconThemeData(color: AppTheme.getTextPrimary(context)),
      ),
      body: Container(
        color: AppTheme.getBackground(context),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _buildDetailCard(
              context,
              'Company Information',
              Icons.business,
              [
                _buildInfoRow(context, 'Company', visit['company_name'] ?? 'N/A'),
                _buildInfoRow(context, 'Contact', visit['contact_person'] ?? 'N/A'),
                _buildInfoRow(context, 'Phone', visit['phone'] ?? 'N/A'),
                _buildInfoRow(context, 'Email', visit['email'] ?? 'N/A'),
              ],
            ),
            const SizedBox(height: 24),
            _buildDetailCard(
              context,
              'Visit Status',
              Icons.info_outline,
              [
                _buildInfoRow(context, 'Date', visit['visit_date'] ?? 'N/A'),
                _buildInfoRow(context, 'Status', (visit['status'] ?? 'Unknown').toString().toUpperCase()),
              ],
            ),
            const SizedBox(height: 24),
            _buildDetailCard(
              context,
              'Notes',
              Icons.notes,
              [
                Text(
                  visit['notes']?.toString().isNotEmpty == true 
                    ? visit['notes'] 
                    : 'No notes provided.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.getTextSecondary(context),
                  ),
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
