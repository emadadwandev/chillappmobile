import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  bool _profileVisible = true;
  bool _activityVisible = true;
  bool _analyticsEnabled = true;
  bool _crashReportsEnabled = true;
  bool _biometricEnabled = false;
  bool _autoLockEnabled = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final profileVisible = await _storage.read(key: 'privacy_profile_visible');
      final activityVisible = await _storage.read(key: 'privacy_activity_visible');
      final analyticsEnabled = await _storage.read(key: 'privacy_analytics');
      final crashReportsEnabled = await _storage.read(key: 'privacy_crash_reports');
      final biometricEnabled = await _storage.read(key: 'security_biometric');
      final autoLockEnabled = await _storage.read(key: 'security_auto_lock');

      setState(() {
        _profileVisible = profileVisible != 'false';
        _activityVisible = activityVisible != 'false';
        _analyticsEnabled = analyticsEnabled != 'false';
        _crashReportsEnabled = crashReportsEnabled != 'false';
        _biometricEnabled = biometricEnabled == 'true';
        _autoLockEnabled = autoLockEnabled == 'true';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveSetting(String key, bool value) async {
    await _storage.write(key: key, value: value.toString());
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & Security'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Privacy Settings
          _buildSection(
            'Privacy',
            [
              _buildSwitchTile(
                'Public Profile',
                'Make your profile visible to other users',
                _profileVisible,
                (value) {
                  setState(() {
                    _profileVisible = value;
                  });
                  _saveSetting('privacy_profile_visible', value);
                },
                Icons.visibility,
              ),
              _buildSwitchTile(
                'Activity Status',
                'Show when you were last active',
                _activityVisible,
                (value) {
                  setState(() {
                    _activityVisible = value;
                  });
                  _saveSetting('privacy_activity_visible', value);
                },
                Icons.access_time,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Data & Analytics
          _buildSection(
            'Data & Analytics',
            [
              _buildSwitchTile(
                'Usage Analytics',
                'Help improve the app with anonymous usage data',
                _analyticsEnabled,
                (value) {
                  setState(() {
                    _analyticsEnabled = value;
                  });
                  _saveSetting('privacy_analytics', value);
                },
                Icons.analytics,
              ),
              _buildSwitchTile(
                'Crash Reports',
                'Send crash reports to help fix bugs',
                _crashReportsEnabled,
                (value) {
                  setState(() {
                    _crashReportsEnabled = value;
                  });
                  _saveSetting('privacy_crash_reports', value);
                },
                Icons.bug_report,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Security Settings
          _buildSection(
            'Security',
            [
              _buildSwitchTile(
                'Biometric Login',
                'Use fingerprint or face recognition',
                _biometricEnabled,
                (value) {
                  setState(() {
                    _biometricEnabled = value;
                  });
                  _saveSetting('security_biometric', value);
                  // TODO: Implement biometric authentication
                  if (value) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Biometric authentication will be enabled in a future update'),
                      ),
                    );
                  }
                },
                Icons.fingerprint,
              ),
              _buildSwitchTile(
                'Auto-Lock',
                'Lock app when in background',
                _autoLockEnabled,
                (value) {
                  setState(() {
                    _autoLockEnabled = value;
                  });
                  _saveSetting('security_auto_lock', value);
                },
                Icons.lock_clock,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Account Actions
          _buildSection(
            'Account',
            [
              _buildActionTile(
                'Change Password',
                'Update your account password',
                Icons.lock,
                () {
                  _showChangePasswordDialog();
                },
              ),
              _buildActionTile(
                'Two-Factor Authentication',
                'Add an extra layer of security',
                Icons.security,
                () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Two-factor authentication coming soon!'),
                    ),
                  );
                },
              ),
              _buildActionTile(
                'Download My Data',
                'Get a copy of your data',
                Icons.download,
                () {
                  _showDataDownloadDialog();
                },
                color: Colors.blue,
              ),
              _buildActionTile(
                'Delete Account',
                'Permanently delete your account',
                Icons.delete_forever,
                () {
                  _showDeleteAccountDialog();
                },
                color: Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
        ),
        Card(
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
    IconData icon,
  ) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.grey[600]),
      ),
      secondary: Icon(
        icon,
        color: Theme.of(context).primaryColor,
      ),
      value: value,
      onChanged: onChanged,
    );
  }

  Widget _buildActionTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap, {
    Color? color,
  }) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(color: color),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.grey[600]),
      ),
      leading: Icon(
        icon,
        color: color ?? Theme.of(context).primaryColor,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  void _showChangePasswordDialog() {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Change Password'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: currentPasswordController,
                  decoration: const InputDecoration(
                    labelText: 'Current Password',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your current password';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: newPasswordController,
                  decoration: const InputDecoration(
                    labelText: 'New Password',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: confirmPasswordController,
                  decoration: const InputDecoration(
                    labelText: 'Confirm New Password',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value != newPasswordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.of(context).pop();
                  // TODO: Implement password change API call
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Password change functionality coming soon!'),
                    ),
                  );
                }
              },
              child: const Text('Change'),
            ),
          ],
        );
      },
    );
  }

  void _showDataDownloadDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Download Your Data'),
          content: const Text(
            'We will prepare a copy of your data and send it to your email address. This may take a few minutes.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // TODO: Implement data download API call
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Data download request submitted!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text('Request'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Account'),
          content: const Text(
            'This action cannot be undone. All your data will be permanently deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // TODO: Implement account deletion API call
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Account deletion functionality will be implemented for security'),
                    backgroundColor: Colors.orange,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
