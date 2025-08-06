import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Contact Section
          _buildSection(
            context,
            'Contact Us',
            [
              _buildContactTile(
                context,
                Icons.email,
                'Email Support',
                'support@festech.com',
                () {
                  _copyToClipboard(context, 'support@festech.com');
                },
              ),
              _buildContactTile(
                context,
                Icons.phone,
                'Phone Support',
                '+20 123 456 7890',
                () {
                  _copyToClipboard(context, '+20 123 456 7890');
                },
              ),
              _buildContactTile(
                context,
                Icons.chat,
                'Live Chat',
                'Chat with our support team',
                () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Live chat coming soon!')),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 24),

          // FAQ Section
          _buildSection(
            context,
            'Frequently Asked Questions',
            [
              _buildFAQTile(
                'How do I book tickets for a festival?',
                'Browse festivals in the app, select your preferred festival, and follow the booking instructions. You can pay securely through our integrated payment system.',
              ),
              _buildFAQTile(
                'Can I cancel or refund my tickets?',
                'Cancellation and refund policies vary by festival. Check the specific festival\'s terms and conditions for details about their refund policy.',
              ),
              _buildFAQTile(
                'How do I add artists to my favorites?',
                'Visit any artist\'s profile and tap the heart icon to add them to your favorites. You can view all your favorite artists in your profile.',
              ),
              _buildFAQTile(
                'Why am I not receiving notifications?',
                'Check your notification settings in the app and ensure notifications are enabled in your device settings. You can customize notification preferences in your profile.',
              ),
              _buildFAQTile(
                'How do I update my profile information?',
                'Go to your profile and tap "Edit Profile" to update your name, email, and other personal information.',
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Quick Actions
          _buildSection(
            context,
            'Quick Actions',
            [
              _buildActionTile(
                context,
                Icons.bug_report,
                'Report a Bug',
                'Help us improve the app',
                () {
                  _showReportDialog(context, 'Bug Report');
                },
              ),
              _buildActionTile(
                context,
                Icons.feedback,
                'Send Feedback',
                'Share your thoughts with us',
                () {
                  _showReportDialog(context, 'Feedback');
                },
              ),
              _buildActionTile(
                context,
                Icons.star_rate,
                'Rate the App',
                'Rate us on the app store',
                () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Redirecting to app store...')),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 24),

          // App Info
          _buildSection(
            context,
            'App Information',
            [
              _buildInfoTile('Version', '1.0.0'),
              _buildInfoTile('Last Updated', 'July 30, 2025'),
              _buildInfoTile('Privacy Policy', 'View our privacy policy', onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Opening privacy policy...')),
                );
              }),
              _buildInfoTile('Terms of Service', 'View terms of service', onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Opening terms of service...')),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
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

  Widget _buildContactTile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.copy),
      onTap: onTap,
    );
  }

  Widget _buildFAQTile(String question, String answer) {
    return ExpansionTile(
      title: Text(
        question,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            answer,
            style: TextStyle(color: Colors.grey[700]),
          ),
        ),
      ],
    );
  }

  Widget _buildActionTile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _buildInfoTile(String title, String value, {VoidCallback? onTap}) {
    return ListTile(
      title: Text(title),
      subtitle: Text(value),
      trailing: onTap != null ? const Icon(Icons.chevron_right) : null,
      onTap: onTap,
    );
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied $text to clipboard'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showReportDialog(BuildContext context, String type) {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(type),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Please describe your ${type.toLowerCase()}:'),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                maxLines: 4,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Type your message here...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$type submitted successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );
  }
}
