import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_schedule.dart';
import '../../providers/user_schedule_provider.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';
import '../artists/artist_detail_screen.dart';

class PersonalScheduleScreen extends StatefulWidget {
  const PersonalScheduleScreen({super.key});

  @override
  State<PersonalScheduleScreen> createState() => _PersonalScheduleScreenState();
}

class _PersonalScheduleScreenState extends State<PersonalScheduleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      if (authProvider.isAuthenticated) {
        context.read<UserScheduleProvider>().loadUserSchedule();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Schedule'),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              _showScheduleSettings(context);
            },
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: Consumer2<AuthProvider, UserScheduleProvider>(
        builder: (context, authProvider, scheduleProvider, child) {
          // Check if user is authenticated
          if (!authProvider.isAuthenticated) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.login,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Login Required',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please login to view your personal schedule',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },
                    child: const Text('Login'),
                  ),
                ],
              ),
            );
          }

          // Show loading state
          if (scheduleProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Show error state
          if (scheduleProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading schedule',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    scheduleProvider.error!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      scheduleProvider.loadUserSchedule();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final schedules = scheduleProvider.schedules;

          // Show empty state
          if (schedules.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.event_note,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Scheduled Performances',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add performances to your schedule to see them here',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          // Show schedule list
          return RefreshIndicator(
            onRefresh: () async {
              await scheduleProvider.loadUserSchedule();
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: schedules.length,
              itemBuilder: (context, index) {
                final schedule = schedules[index];
                return _buildScheduleCard(context, schedule);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildScheduleCard(BuildContext context, UserSchedule schedule) {
    final theme = Theme.of(context);
    final performance = schedule.performance;
    
    if (performance == null) {
      return const SizedBox.shrink();
    }

    final now = DateTime.now();
    final isUpcoming = performance.startTime.isAfter(now);
    final isLive = performance.startTime.isBefore(now) && performance.endTime.isAfter(now);
    
    Color statusColor;
    String statusText;
    IconData statusIcon;
    
    if (isLive) {
      statusColor = Colors.green;
      statusText = 'LIVE NOW';
      statusIcon = Icons.radio_button_checked;
    } else if (isUpcoming) {
      statusColor = Colors.blue;
      statusText = 'UPCOMING';
      statusIcon = Icons.schedule;
    } else {
      statusColor = Colors.grey;
      statusText = 'ENDED';
      statusIcon = Icons.check_circle_outline;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ArtistDetailScreen(artist: performance.artist),
            ),
          );
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Artist and Status
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          performance.artist.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          performance.artist.genre,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 12, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Stage and Time Information
              Row(
                children: [
                  Icon(Icons.place, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    performance.stage?.name ?? 'Unknown Stage',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    '${_formatTime(performance.startTime)} - ${_formatTime(performance.endTime)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
              
              // Date
              const SizedBox(height: 4),
              Text(
                _formatDateTime(performance.startTime),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),

              // Alarm Info
              if (schedule.alarmEnabled) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.orange[200]!),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.alarm, size: 12, color: Colors.orange[600]),
                      const SizedBox(width: 4),
                      Text(
                        'Alarm ${schedule.alarmMinutesBefore} minutes before',
                        style: TextStyle(
                          color: Colors.orange[600],
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Notes
              if (schedule.notes != null && schedule.notes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    schedule.notes!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // Actions
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      _editScheduleItem(context, schedule);
                    },
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      _removeFromSchedule(context, schedule);
                    },
                    icon: const Icon(Icons.delete, size: 16),
                    label: const Text('Remove'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _editScheduleItem(BuildContext context, UserSchedule schedule) {
    showDialog(
      context: context,
      builder: (context) => EditScheduleDialog(schedule: schedule),
    );
  }

  void _removeFromSchedule(BuildContext context, UserSchedule schedule) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove from Schedule'),
        content: Text(
          'Are you sure you want to remove "${schedule.performance?.artist.name}" from your schedule?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final scheduleProvider = context.read<UserScheduleProvider>();
              final success = await scheduleProvider.removeFromSchedule(schedule.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success 
                        ? 'Removed from schedule' 
                        : 'Failed to remove from schedule'),
                  ),
                );
              }
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  void _showScheduleSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Schedule Settings'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.alarm),
              title: Text('Default Alarm Time'),
              subtitle: Text('30 minutes before performance'),
            ),
            ListTile(
              leading: Icon(Icons.notifications),
              title: Text('Push Notifications'),
              subtitle: Text('Enabled for upcoming performances'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    
    return '${days[dateTime.weekday - 1]}, ${months[dateTime.month - 1]} ${dateTime.day}';
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final amPm = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    
    return '$hour12:$minute $amPm';
  }
}

class EditScheduleDialog extends StatefulWidget {
  final UserSchedule schedule;

  const EditScheduleDialog({
    super.key,
    required this.schedule,
  });

  @override
  State<EditScheduleDialog> createState() => _EditScheduleDialogState();
}

class _EditScheduleDialogState extends State<EditScheduleDialog> {
  late bool _alarmEnabled;
  late int _alarmMinutesBefore;
  late TextEditingController _notesController;

  final List<int> _alarmOptions = [5, 10, 15, 30, 45, 60, 120]; // Minutes

  @override
  void initState() {
    super.initState();
    _alarmEnabled = widget.schedule.alarmEnabled;
    _alarmMinutesBefore = widget.schedule.alarmMinutesBefore;
    _notesController = TextEditingController(text: widget.schedule.notes ?? '');
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Schedule Item'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Alarm toggle
            SwitchListTile(
              title: const Text('Enable Alarm'),
              subtitle: const Text('Get notified before the performance'),
              value: _alarmEnabled,
              onChanged: (value) {
                setState(() {
                  _alarmEnabled = value;
                });
              },
            ),

            // Alarm timing
            if (_alarmEnabled) ...[
              const SizedBox(height: 16),
              const Text('Notify me:'),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                value: _alarmMinutesBefore,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: _alarmOptions.map((minutes) {
                  String label;
                  if (minutes < 60) {
                    label = '$minutes minutes before';
                  } else {
                    final hours = minutes ~/ 60;
                    label = hours == 1 ? '1 hour before' : '$hours hours before';
                  }
                  return DropdownMenuItem(
                    value: minutes,
                    child: Text(label),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _alarmMinutesBefore = value;
                    });
                  }
                },
              ),
            ],

            const SizedBox(height: 16),

            // Notes
            const Text('Notes:'),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Add personal notes...',
                isDense: true,
              ),
              maxLines: 3,
              maxLength: 1000,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            final scheduleProvider = context.read<UserScheduleProvider>();
            final success = await scheduleProvider.updateScheduleItem(
              widget.schedule.id,
              alarmEnabled: _alarmEnabled,
              alarmMinutesBefore: _alarmMinutesBefore,
              notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
            );
            
            if (mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success 
                      ? 'Schedule updated successfully' 
                      : 'Failed to update schedule'),
                ),
              );
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
