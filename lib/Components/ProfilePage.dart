import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Providers/ThemeProvider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({Key? key}) : super(key: key);

  void _showDetail(BuildContext context, String title, String content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  content,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.6,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? screenWidth * 0.1 : 16.0,
            vertical: 24.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Information Section
              Center(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: isTablet ? 70 : 50,
                          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                          child: Icon(
                            Icons.person,
                            size: isTablet ? 80 : 60,
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit,
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Shivanshu Dev',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      'shivanshu@example.com',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              // Settings Section
              _buildSectionTitle(context, 'Preferences'),
              const SizedBox(height: 12),
              _buildSettingsCard(context, [
                Consumer<ThemeProvider>(
                  builder: (context, themeProvider, child) {
                    return ListTile(
                      leading: _buildIcon(context, themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode),
                      title: const Text('Dark Mode'),
                      trailing: Switch(
                        value: themeProvider.isDarkMode,
                        onChanged: (value) => themeProvider.toggleTheme(),
                      ),
                    );
                  },
                ),
                _buildListTile(
                  context,
                  Icons.notifications_outlined,
                  'Notifications',
                  onTap: () => _showDetail(context, 'Notifications',
                    'Stay updated with the latest activity in your storage.\n\n'
                    '• New Note Alerts: Notifies you when a shared note is updated.\n'
                    '• File Storage Alerts: Notifies you when storage is nearly full.\n'
                    '• System Updates: Keep your app running smoothly with regular updates.\n\n'
                    'Currently, all notification channels are managed system-wide. You can toggle specific alerts in your device settings.'),
                ),
                _buildListTile(
                  context,
                  Icons.security_outlined,
                  'Security',
                  onTap: () => _showDetail(context, 'Security',
                    'Your data security is our top priority.\n\n'
                    '• End-to-End Encryption: All your notes and personal files are encrypted locally before being stored.\n'
                    '• Biometric Lock: Support for Fingerprint and Face ID is coming soon in the next update.\n'
                    '• Data Privacy: We never share your files with third parties.\n\n'
                    'Recommendations:\n'
                    '1. Use a strong password for your device.\n'
                    '2. Regularly clear your app cache for privacy.\n'
                    '3. Enable cloud backup only over secure networks.'),
                ),
              ]),
              const SizedBox(height: 24),
              _buildSectionTitle(context, 'Information'),
              const SizedBox(height: 12),
              _buildSettingsCard(context, [
                _buildListTile(
                  context,
                  Icons.info_outline,
                  'About Us',
                  onTap: () => _showDetail(context, 'About Us',
                    'Dynamite App Development is dedicated to creating productivity tools that empower users to manage their digital lives with ease.\n\n'
                    'Founded in 2024, our mission is to build software that is fast, secure, and beautiful. We believe that file management should be a seamless experience, not a chore.'),
                ),
                _buildListTile(
                  context,
                  Icons.apps_outlined,
                  'About the App',
                  onTap: () => _showDetail(context, 'About the App',
                    'Dynamite File Management is your all-in-one solution for notes and files.\n\n'
                    'Features:\n'
                    '• Rich Note Editor: Control font size, color, and basic formatting.\n'
                    '• File Organization: Categorize your files and manage folders effortlessly.\n'
                    '• Media Integration: Attach images, audio, and links to your notes.\n'
                    '• Theme Support: Seamlessly switch between light and dark modes.\n\n'
                    'Version: 1.0.0 (Build 2024.1)'),
                ),
                _buildListTile(
                  context,
                  Icons.description_outlined,
                  'Terms and Conditions',
                  onTap: () => _showDetail(context, 'Terms and Conditions',
                    'By using Dynamite File Management, you agree to the following terms:\n\n'
                    '1. Use of Content: You are responsible for all content created and stored within the app.\n'
                    '2. Privacy: We value your privacy and only store data locally unless specifically requested by you.\n'
                    '3. Service Limitations: While we strive for 100% uptime, the app is provided "as-is" without warranty.\n'
                    '4. Intellectual Property: The software and its design are the property of Dynamite App Development.\n\n'
                    'Please read our full Privacy Policy on our website for more details.'),
                ),
              ]),
              const SizedBox(height: 24),
              _buildSectionTitle(context, 'Support'),
              const SizedBox(height: 12),
              _buildSettingsCard(context, [
                _buildListTile(
                  context,
                  Icons.help_outline,
                  'Help & Support',
                  onTap: () => _showDetail(context, 'Help & Support',
                    'Need assistance? We are here to help.\n\n'
                    '• FAQ: Check our website for frequently asked questions.\n'
                    '• Contact Us: Email support@dynamiteapp.com for direct help.\n'
                    '• Feedback: Have a feature request? Let us know!\n\n'
                    'Response time is typically within 24-48 business hours.'),
                ),
              ]),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.withOpacity(0.1),
                    foregroundColor: Colors.red,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    // TODO: Implement actual logout
                  },
                  child: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context, List<Widget> children) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildIcon(BuildContext context, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 22),
    );
  }

  Widget _buildListTile(BuildContext context, IconData icon, String title, {VoidCallback? onTap}) {
    return ListTile(
      leading: _buildIcon(context, icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }
}
