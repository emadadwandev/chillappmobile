import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  bool _pushNotifications = true;
  bool _emailNotifications = true;
  bool _announcements = true;
  bool _festivalReminders = true;
  bool _artistUpdates = true;
  bool _scheduleChanges = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final pushNotifications = await _storage.read(key: 'push_notifications');
      final emailNotifications = await _storage.read(key: 'email_notifications');
      final announcements = await _storage.read(key: 'notifications_announcements');
      final festivalReminders = await _storage.read(key: 'notifications_festival_reminders');
      final artistUpdates = await _storage.read(key: 'notifications_artist_updates');
      final scheduleChanges = await _storage.read(key: 'notifications_schedule_changes');
      final soundEnabled = await _storage.read(key: 'notifications_sound');
      final vibrationEnabled = await _storage.read(key: 'notifications_vibration');

      setState(() {
        _pushNotifications = pushNotifications != 'false';
        _emailNotifications = emailNotifications != 'false';
        _announcements = announcements != 'false';
        _festivalReminders = festivalReminders != 'false';
        _artistUpdates = artistUpdates != 'false';
        _scheduleChanges = scheduleChanges != 'false';
        _soundEnabled = soundEnabled != 'false';
        _vibrationEnabled = vibrationEnabled != 'false';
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
        title: const Text('Notification Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // General Settings
          _buildSection(
            'General',
            [
              _buildSwitchTile(
                'Push Notifications',
                'Receive notifications on your device',
                _pushNotifications,
                (value) {
                  setState(() {
                    _pushNotifications = value;
                  });
                  _saveSetting('push_notifications', value);
                },
                Icons.notifications,
              ),
              _buildSwitchTile(
                'Email Notifications',
                'Receive notifications via email',
                _emailNotifications,
                (value) {
                  setState(() {
                    _emailNotifications = value;
                  });
                  _saveSetting('email_notifications', value);
                },
                Icons.email,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Content Settings
          _buildSection(
            'Content',
            [
              _buildSwitchTile(
                'Announcements',
                'Important festival announcements',
                _announcements,
                (value) {
                  setState(() {
                    _announcements = value;
                  });
                  _saveSetting('notifications_announcements', value);
                },
                Icons.campaign,
                enabled: _pushNotifications || _emailNotifications,
              ),
              _buildSwitchTile(
                'Festival Reminders',
                'Reminders for upcoming festivals',
                _festivalReminders,
                (value) {
                  setState(() {
                    _festivalReminders = value;
                  });
                  _saveSetting('notifications_festival_reminders', value);
                },
                Icons.event,
                enabled: _pushNotifications || _emailNotifications,
              ),
              _buildSwitchTile(
                'Artist Updates',
                'Updates from your favorite artists',
                _artistUpdates,
                (value) {
                  setState(() {
                    _artistUpdates = value;
                  });
                  _saveSetting('notifications_artist_updates', value);
                },
                Icons.person,
                enabled: _pushNotifications || _emailNotifications,
              ),
              _buildSwitchTile(
                'Schedule Changes',
                'Changes to performance schedules',
                _scheduleChanges,
                (value) {
                  setState(() {
                    _scheduleChanges = value;
                  });
                  _saveSetting('notifications_schedule_changes', value);
                },
                Icons.schedule,
                enabled: _pushNotifications || _emailNotifications,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Sound & Vibration
          _buildSection(
            'Sound & Vibration',
            [
              _buildSwitchTile(
                'Sound',
                'Play sound for notifications',
                _soundEnabled,
                (value) {
                  setState(() {
                    _soundEnabled = value;
                  });
                  _saveSetting('notifications_sound', value);
                },
                Icons.volume_up,
                enabled: _pushNotifications,
              ),
              _buildSwitchTile(
                'Vibration',
                'Vibrate for notifications',
                _vibrationEnabled,
                (value) {
                  setState(() {
                    _vibrationEnabled = value;
                  });
                  _saveSetting('notifications_vibration', value);
                },
                Icons.vibration,
                enabled: _pushNotifications,
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Reset to Defaults
          Center(
            child: TextButton(
              onPressed: () {
                _showResetDialog();
              },
              child: const Text('Reset to Defaults'),
            ),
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
    IconData icon, {
    bool enabled = true,
  }) {
    return SwitchListTile(
      title: Text(
        title,
        style: TextStyle(
          color: enabled ? null : Colors.grey,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: enabled ? Colors.grey[600] : Colors.grey[400],
        ),
      ),
      secondary: Icon(
        icon,
        color: enabled ? Theme.of(context).primaryColor : Colors.grey,
      ),
      value: enabled ? value : false,
      onChanged: enabled ? onChanged : null,
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reset Settings'),
          content: const Text('This will reset all notification settings to their default values. Continue?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _resetToDefaults();
              },
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _resetToDefaults() async {
    setState(() {
      _pushNotifications = true;
      _emailNotifications = true;
      _announcements = true;
      _festivalReminders = true;
      _artistUpdates = true;
      _scheduleChanges = true;
      _soundEnabled = true;
      _vibrationEnabled = true;
    });

    // Save all defaults
    await _saveSetting('push_notifications', true);
    await _saveSetting('email_notifications', true);
    await _saveSetting('notifications_announcements', true);
    await _saveSetting('notifications_festival_reminders', true);
    await _saveSetting('notifications_artist_updates', true);
    await _saveSetting('notifications_schedule_changes', true);
    await _saveSetting('notifications_sound', true);
    await _saveSetting('notifications_vibration', true);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings reset to defaults'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
