import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';

class NewVisitScreen extends StatefulWidget {
  const NewVisitScreen({super.key});

  @override
  State<NewVisitScreen> createState() => _NewVisitScreenState();
}

class _NewVisitScreenState extends State<NewVisitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyController = TextEditingController();
  final _contactController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _notesController = TextEditingController();
  
  DateTime? _visitDate;
  String _status = 'scheduled';
  bool _isLoading = false;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _visitDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              surface: AppTheme.getSurface(context),
              onSurface: AppTheme.getTextPrimary(context),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _visitDate) {
      setState(() {
        _visitDate = picked;
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_visitDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a visit date'), backgroundColor: AppTheme.error),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        await Supabase.instance.client.from('field_visits').insert({
          'user_id': user.id,
          'company_name': _companyController.text,
          'contact_person': _contactController.text,
          'phone': _phoneController.text,
          'email': _emailController.text,
          'visit_date': _visitDate!.toIso8601String().split('T').first,
          'status': _status,
          'notes': _notesController.text,
        });
      } else {
        await Future.delayed(const Duration(seconds: 1));
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Visit added successfully!'), backgroundColor: Colors.green),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.error),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _companyController.dispose();
    _contactController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: AppTheme.getSurface(context).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.getBorder(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: TextStyle(color: AppTheme.getTextPrimary(context)),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: AppTheme.getTextSecondary(context).withValues(alpha: 0.8)),
          prefixIcon: maxLines == 1 ? Icon(icon, color: AppTheme.cyanAccent) : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppTheme.primary, width: 2),
          ),
          contentPadding: EdgeInsets.all(maxLines > 1 ? 16 : 0),
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('Record New Visit', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.getTextPrimary(context))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.getTextPrimary(context)),
      ),
      body: Stack(
        children: [
          Container(color: AppTheme.getBackground(context)),
          Positioned(
            top: -100, right: -100,
            child: Container(width: 300, height: 300, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.primary)),
          ),
          Positioned(
            bottom: -50, left: -100,
            child: Container(width: 250, height: 250, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.cyanAccent)),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
            child: Container(color: AppTheme.getBackground(context).withValues(alpha: 0.5)),
          ),

          SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                children: [
                  Text('Company Details', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 22)),
                  const SizedBox(height: 24),
                  
                  _buildTextField(
                    controller: _companyController,
                    label: 'Company Name',
                    icon: Icons.business,
                    validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                  ),
                  _buildTextField(controller: _contactController, label: 'Contact Person', icon: Icons.person_outline),
                  _buildTextField(controller: _phoneController, label: 'Phone Number', icon: Icons.phone_outlined, keyboardType: TextInputType.phone),
                  _buildTextField(controller: _emailController, label: 'Email Address', icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),

                  const SizedBox(height: 16),
                  Text('Visit Information', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 22)),
                  const SizedBox(height: 24),

                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: AppTheme.getSurface(context).withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.getBorder(context)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      title: Text(
                        _visitDate == null ? 'Select Visit Date' : 'Date: ${_visitDate!.toIso8601String().split('T').first}',
                        style: TextStyle(
                          color: _visitDate == null ? AppTheme.getTextSecondary(context) : AppTheme.getTextPrimary(context),
                          fontSize: 16,
                        ),
                      ),
                      leading: const Icon(Icons.calendar_today, color: AppTheme.cyanAccent),
                      trailing: Icon(Icons.chevron_right, color: AppTheme.getTextSecondary(context)),
                      onTap: () => _selectDate(context),
                    ),
                  ),

                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.getSurface(context).withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.getBorder(context)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _status,
                        icon: const Icon(Icons.arrow_drop_down, color: AppTheme.cyanAccent),
                        dropdownColor: AppTheme.getSurface(context),
                        isExpanded: true,
                        style: TextStyle(color: AppTheme.getTextPrimary(context), fontSize: 16),
                        items: [
                          DropdownMenuItem(value: 'scheduled', child: Text('Scheduled', style: TextStyle(color: AppTheme.getTextPrimary(context)))),
                          DropdownMenuItem(value: 'completed', child: Text('Completed', style: TextStyle(color: AppTheme.getTextPrimary(context)))),
                          DropdownMenuItem(value: 'cancelled', child: Text('Cancelled', style: TextStyle(color: AppTheme.getTextPrimary(context)))),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _status = val);
                        },
                      ),
                    ),
                  ),

                  _buildTextField(controller: _notesController, label: 'Notes / Summary', icon: Icons.notes, maxLines: 4),

                  const SizedBox(height: 32),
                  
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.cyanAccent]),
                      boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 8))],
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: _isLoading 
                          ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('SAVE VISIT', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2)),
                    ),
                  ),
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
