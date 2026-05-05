import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../main.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  String _userName = 'Demo User';
  String _userEmail = 'demo.user@marketpro.com';
  String _userRole = 'Field Marketer';
  String _avatarInitials = 'DM';

  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      try {
        final data = await Supabase.instance.client
            .from('users')
            .select('name, email, role')
            .eq('id', user.id)
            .single();
        if (mounted) {
          setState(() {
            _userName = data['name'] ?? user.email?.split('@').first ?? 'User';
            _userEmail = data['email'] ?? user.email ?? '';
            _userRole = (data['role'] as String?)?.toUpperCase() ?? 'USER';
            final parts = _userName.trim().split(' ');
            if (parts.length > 1) {
              _avatarInitials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
            } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
              _avatarInitials = parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
            }
          });
        }
      } catch (e) {
        // Fallback to auth email if users table query fails
        if (mounted) {
          setState(() {
            _userEmail = user.email ?? _userEmail;
            _userName = user.email?.split('@').first ?? 'User';
            _avatarInitials = _userName.substring(0, _userName.length >= 2 ? 2 : 1).toUpperCase();
          });
        }
      }
    }
  }

  Future<void> _signOut(BuildContext context) async {
    await Supabase.instance.client.auth.signOut();
    if (context.mounted) {
      context.go('/login');
    }
  }

  void _showRenameDialog() {
    final controller = TextEditingController(text: _userName);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.getSurface(context),
          title: Text(
            'Edit Profile',
            style: TextStyle(color: AppTheme.getTextPrimary(context)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                style: TextStyle(color: AppTheme.getTextPrimary(context)),
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  labelStyle: TextStyle(
                    color: AppTheme.getTextSecondary(context),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: AppTheme.getBorder(context)),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: AppTheme.cyanAccent),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Note: To change profile picture, a native image picker plugin is required. For now, initials will update automatically.',
                style: TextStyle(
                  color: AppTheme.getTextSecondary(context),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppTheme.getTextSecondary(context)),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _userName = controller.text;
                  final parts = _userName.trim().split(' ');
                  if (parts.length > 1) {
                    _avatarInitials = '${parts[0][0]}${parts[1][0]}'
                        .toUpperCase();
                  } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
                    _avatarInitials = parts[0].substring(0, 2).toUpperCase();
                  }
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile updated successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
              ),
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showSettingsDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.getBackground(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        bool isDark = ref.read(themeModeProvider) == ThemeMode.dark;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'App Settings',
                    style: Theme.of(
                      context,
                    ).textTheme.displayLarge?.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 24),
                  SwitchListTile(
                    title: Text(
                      'Enable Notifications',
                      style: TextStyle(color: AppTheme.getTextPrimary(context)),
                    ),
                    activeThumbColor: AppTheme.cyanAccent,
                    value: _notificationsEnabled,
                    onChanged: (bool value) {
                      setModalState(() => _notificationsEnabled = value);
                      setState(() => _notificationsEnabled = value);
                    },
                  ),
                  SwitchListTile(
                    title: Text(
                      'Dark Theme',
                      style: TextStyle(color: AppTheme.getTextPrimary(context)),
                    ),
                    activeThumbColor: AppTheme.cyanAccent,
                    value: isDark,
                    onChanged: (bool value) {
                      setModalState(() => isDark = value);
                      ref.read(themeModeProvider.notifier).state = value
                          ? ThemeMode.dark
                          : ThemeMode.light;
                    },
                  ),
                  ListTile(
                    title: Text(
                      'Clear App Cache',
                      style: TextStyle(color: AppTheme.getTextPrimary(context)),
                    ),
                    trailing: Icon(
                      Icons.delete_outline,
                      color: AppTheme.getTextSecondary(context),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Cache cleared successfully.'),
                          backgroundColor: AppTheme.primary,
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showNotificationsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.getSurface(context),
          title: Text(
            'Notifications',
            style: TextStyle(color: AppTheme.getTextPrimary(context)),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: [
                _buildNotificationItem(
                  'New Lead Assigned',
                  'You have been assigned to follow up with Global Logistics.',
                  '2h ago',
                ),
                _buildNotificationItem(
                  'Target Reached!',
                  'Congratulations! You hit your monthly visit goal.',
                  '1d ago',
                ),
                _buildNotificationItem(
                  'System Update',
                  'MarketPro app was updated to version 1.1.0.',
                  '3d ago',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Close',
                style: TextStyle(color: AppTheme.cyanAccent),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildNotificationItem(String title, String body, String time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppTheme.getTextPrimary(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                time,
                style: TextStyle(
                  color: AppTheme.getTextSecondary(context),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: TextStyle(
              color: AppTheme.getTextSecondary(context),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Divider(color: AppTheme.getBorder(context), height: 1),
        ],
      ),
    );
  }

  void _showHelpSupportDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.getSurface(context),
          title: Text(
            'Help & Support',
            style: TextStyle(color: AppTheme.getTextPrimary(context)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.support_agent,
                size: 64,
                color: AppTheme.cyanAccent,
              ),
              const SizedBox(height: 16),
              Text(
                'Need assistance? Our support team is available 24/7.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.getTextSecondary(context)),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Opening email client...'),
                      backgroundColor: AppTheme.primary,
                    ),
                  );
                },
                icon: const Icon(Icons.email, color: Colors.white),
                label: const Text(
                  'Email Support',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Starting live chat...'),
                      backgroundColor: AppTheme.cyanAccent,
                    ),
                  );
                },
                icon: const Icon(Icons.chat_bubble, color: Colors.black),
                label: const Text(
                  'Live Chat',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.cyanAccent,
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Close',
                style: TextStyle(color: AppTheme.getTextSecondary(context)),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.getBackground(context),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 48),
              // Avatar
              GestureDetector(
                onTap: _showRenameDialog,
                child: Center(
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [AppTheme.primary, AppTheme.cyanAccent],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withValues(alpha: 0.3),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            _avatarInitials,
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.getSurface(context),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.getBackground(context),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: AppTheme.cyanAccent,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _userName,
                    style: Theme.of(
                      context,
                    ).textTheme.displayLarge?.copyWith(fontSize: 24),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.edit,
                      color: AppTheme.getTextSecondary(context),
                      size: 18,
                    ),
                    onPressed: _showRenameDialog,
                  ),
                ],
              ),
              Text(_userEmail, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 4),
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.getSurface(context),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.primary.withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  _userRole.toUpperCase(),
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              const SizedBox(height: 48),

              // Profile Options
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.getSurface(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.getBorder(context)),
                  ),
                  child: Column(
                    children: [
                      _buildListTile(
                        icon: Icons.settings_outlined,
                        title: 'Settings',
                        onTap: _showSettingsDialog,
                      ),
                      Divider(height: 1, color: AppTheme.getBorder(context)),
                      _buildListTile(
                        icon: Icons.notifications_none_outlined,
                        title: 'Notifications',
                        trailingWidget: _notificationsEnabled
                            ? Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: AppTheme.error,
                                  shape: BoxShape.circle,
                                ),
                                child: const Text(
                                  '3',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                            : null,
                        onTap: _showNotificationsDialog,
                      ),
                      Divider(height: 1, color: AppTheme.getBorder(context)),
                      _buildListTile(
                        icon: Icons.help_outline,
                        title: 'Help & Support',
                        onTap: _showHelpSupportDialog,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 24.0,
                ),
                child: ElevatedButton(
                  onPressed: () => _signOut(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: AppTheme.error,
                    side: const BorderSide(color: AppTheme.error),
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Sign Out'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Widget? trailingWidget,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.cyanAccent),
      title: Text(
        title,
        style: TextStyle(color: AppTheme.getTextPrimary(context)),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?trailingWidget,
          if (trailingWidget != null) const SizedBox(width: 8),
          Icon(Icons.chevron_right, color: AppTheme.getTextSecondary(context)),
        ],
      ),
      onTap: onTap,
    );
  }
}
