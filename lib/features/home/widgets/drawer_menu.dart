import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/text_styles.dart';
import '../../../shared/widgets/avatar_widget.dart';

/// Drawer Menu Widget - Navigation drawer for authenticated screens
class DrawerMenu extends StatelessWidget {
  final String userName;
  final UserRole userRole;
  final VoidCallback? onProfileTap;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onLogout;

  const DrawerMenu({
    Key? key,
    required this.userName,
    required this.userRole,
    this.onProfileTap,
    this.onSettingsTap,
    this.onLogout,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.card,
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: AppColors.accentGradient,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AvatarWidget(
                    name: userName,
                    size: 56,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    userName,
                    style: AppTextStyles.titleSmall.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    userRole.displayName,
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            // Navigation Items
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // Chat
                  ListTile(
                    leading: const Icon(Icons.chat_outlined),
                    title: const Text('Messages'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).pushNamed(AppRoutes.chatList);
                    },
                  ),

                  // Groups
                  ListTile(
                    leading: const Icon(Icons.people_outlined),
                    title: const Text('Groups'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).pushNamed(AppRoutes.groupList);
                    },
                  ),

                  // QR (Personnel only)
                  if (userRole == UserRole.personnel)
                    ListTile(
                      leading: const Icon(Icons.qr_code_outlined),
                      title: const Text('QR Code'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.of(context).pushNamed(AppRoutes.qrDisplay);
                      },
                    ),

                  // Admin Dashboard (Admin only)
                  if (userRole == UserRole.admin)
                    ListTile(
                      leading: const Icon(Icons.admin_panel_settings_outlined),
                      title: const Text('Admin Dashboard'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.of(context)
                            .pushNamed(AppRoutes.adminDashboard);
                      },
                    ),

                  const Divider(),

                  // Profile
                  ListTile(
                    leading: const Icon(Icons.person_outlined),
                    title: const Text('Profile'),
                    onTap: () {
                      Navigator.pop(context);
                      onProfileTap?.call();
                    },
                  ),

                  // Settings
                  ListTile(
                    leading: const Icon(Icons.settings_outlined),
                    title: const Text('Settings'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).pushNamed(AppRoutes.settings);
                    },
                  ),
                ],
              ),
            ),

            // Logout Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  onPressed: () {
                    Navigator.pop(context);
                    onLogout?.call();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple Menu Item
class MenuItemWidget extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;
  final bool isSelected;

  const MenuItemWidget({
    Key? key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
    this.isSelected = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppColors.accentBlue : iconColor,
      ),
      title: Text(
        label,
        style: isSelected
            ? AppTextStyles.titleSmall.copyWith(
                color: AppColors.accentBlue,
              )
            : AppTextStyles.titleSmall,
      ),
      selected: isSelected,
      onTap: onTap,
    );
  }
}
