import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../controllers/settings_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  int? _selectedLogoutTime;

  @override
  void initState() {
    super.initState();
    final controller = context.read<SettingsController>();
    _nameController = TextEditingController(text: controller.userName);
    _emailController = TextEditingController(text: controller.email);
    _phoneController = TextEditingController(text: controller.phone);
    _selectedLogoutTime = controller.autoLogoutMinutes;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Settings',
        showBackButton: true,
      ),
      body: Consumer<SettingsController>(
        builder: (context, settings, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Account Settings Section
            _buildSectionHeader('Account Settings'),
            _buildSettingCard(
              title: 'Name',
              child: TextField(
                controller: _nameController,
                decoration: _inputDecoration('Your name'),
              ),
            ),
            _buildSettingCard(
              title: 'Email',
              child: TextField(
                controller: _emailController,
                decoration: _inputDecoration('Your email'),
              ),
            ),
            _buildSettingCard(
              title: 'Phone',
              child: TextField(
                controller: _phoneController,
                decoration: _inputDecoration('Your phone'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: CustomButton(
                label: 'Update Profile',
                onPressed: () {
                  settings.updateProfile(
                    name: _nameController.text,
                    email: _emailController.text,
                    phone: _phoneController.text,
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile updated')),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Notification Settings Section
            _buildSectionHeader('Notifications'),
            _buildToggleSetting(
              title: 'All Notifications',
              value: settings.notificationsEnabled,
              onChanged: settings.setNotificationsEnabled,
            ),
            if (settings.notificationsEnabled) ...[
              _buildToggleSetting(
                title: 'Message Notifications',
                value: settings.messageNotifications,
                onChanged: settings.setMessageNotifications,
                indent: true,
              ),
              _buildToggleSetting(
                title: 'Group Notifications',
                value: settings.groupNotifications,
                onChanged: settings.setGroupNotifications,
                indent: true,
              ),
              _buildToggleSetting(
                title: 'System Notifications',
                value: settings.systemNotifications,
                onChanged: settings.setSystemNotifications,
                indent: true,
              ),
              _buildDropdownSetting(
                title: 'Notification Sound',
                value: settings.notificationSound,
                items: ['default', 'bell', 'chime', 'silent'],
                onChanged: settings.setNotificationSound,
              ),
            ],
            const SizedBox(height: 24),

            // Privacy Settings Section
            _buildSectionHeader('Privacy'),
            _buildToggleSetting(
              title: 'Online Status',
              value: settings.onlineStatus,
              onChanged: settings.setOnlineStatus,
            ),
            _buildToggleSetting(
              title: 'Read Receipts',
              value: settings.readReceipts,
              onChanged: settings.setReadReceipts,
            ),
            _buildToggleSetting(
              title: 'Show Last Seen',
              value: settings.lastSeenVisible,
              onChanged: settings.setLastSeenVisible,
            ),
            _buildToggleSetting(
              title: 'Allow Group Invites',
              value: settings.allowGroupInvites,
              onChanged: settings.setAllowGroupInvites,
            ),
            const SizedBox(height: 24),

            // Security Settings Section
            _buildSectionHeader('Security'),
            _buildToggleSetting(
              title: 'Biometric Authentication',
              value: settings.biometricAuth,
              onChanged: settings.setBiometricAuth,
            ),
            _buildToggleSetting(
              title: 'Two-Factor Authentication',
              value: settings.twoFactorAuth,
              onChanged: settings.setTwoFactorAuth,
            ),
            _buildToggleSetting(
              title: 'Login Notifications',
              value: settings.loginNotifications,
              onChanged: settings.setLoginNotifications,
            ),
            _buildDropdownSetting(
              title: 'Auto Logout Timer',
              value: '$_selectedLogoutTime min',
              items: ['15 min', '30 min', '60 min', 'Never'],
              onChanged: (value) {
                final minutes = value.contains('min')
                    ? int.parse(value.split(' ')[0])
                    : 0;
                setState(() => _selectedLogoutTime = minutes);
                settings.setAutoLogout(minutes);
              },
            ),
            const SizedBox(height: 24),

            // Display Settings Section
            _buildSectionHeader('Display'),
            _buildToggleSetting(
              title: 'Dark Mode',
              value: settings.darkMode,
              onChanged: settings.setDarkMode,
            ),
            _buildDropdownSetting(
              title: 'Font Size',
              value: settings.fontSize.toUpperCase(),
              items: ['SMALL', 'MEDIUM', 'LARGE'],
              onChanged: (value) {
                settings.setFontSize(value.toLowerCase());
              },
            ),
            const SizedBox(height: 24),

            // Activity Settings Section
            _buildSectionHeader('Activity'),
            _buildToggleSetting(
              title: 'Track Activity',
              value: settings.trackActivity,
              onChanged: settings.setTrackActivity,
            ),
            _buildToggleSetting(
              title: 'Share Location',
              value: settings.shareLocation,
              onChanged: settings.setShareLocation,
            ),
            const SizedBox(height: 24),

            // Reset Settings
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Reset Settings?'),
                    content: const Text(
                      'This will reset all settings to their default values.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          settings.resetToDefaults();
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Settings reset to defaults'),
                            ),
                          );
                        },
                        child: const Text(
                          'Reset',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.red.withOpacity(0.3),
                  ),
                ),
                child: Center(
                  child: Text(
                    'Reset All Settings',
                    style: AppTextStyles.body.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Version Info
            Center(
              child: Text(
                'Version 1.0.0',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.muted,
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 8,
        bottom: 12,
        left: 8,
      ),
      child: Text(
        title,
        style: AppTextStyles.titleMedium.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSettingCard({
    required String title,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.muted.withOpacity(0.1),
          ),
          boxShadow: AppColors.softShadowSmall,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.secondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildToggleSetting({
    required String title,
    required bool value,
    required Function(bool) onChanged,
    bool indent = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: 8,
        left: indent ? 24 : 0,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.muted.withOpacity(0.1),
          ),
          boxShadow: AppColors.softShadowSmall,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.accentGradient.colors.first,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownSetting({
    required String title,
    required String value,
    required List<String> items,
    required Function(String) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.muted.withOpacity(0.1),
          ),
          boxShadow: AppColors.softShadowSmall,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppTextStyles.body.copyWith(
                color: AppColors.primary,
              ),
            ),
            DropdownButton<String>(
              value: value,
              items: items
                  .map(
                    (item) => DropdownMenuItem(
                      value: item,
                      child: Text(item),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) onChanged(val);
              },
              underline: const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: AppColors.muted.withOpacity(0.2),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: AppColors.accentGradient.colors.first,
        ),
      ),
    );
  }
}
