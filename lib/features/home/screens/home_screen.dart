import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/text_styles.dart';
import '../../../shared/layouts/main_scaffold.dart';
import '../../../shared/widgets/avatar_widget.dart';
import '../../../shared/widgets/badge_widget.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../controllers/home_controller.dart';
import '../widgets/drawer_menu.dart';
import '../widgets/home_appbar.dart';

/// Home Screen - Main dashboard after authentication
class HomeScreen extends StatefulWidget {
  final UserRole? userRole;
  final String? userName;

  const HomeScreen({
    Key? key,
    this.userRole,
    this.userName = 'User',
  }) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late HomeController _homeController;

  @override
  void initState() {
    super.initState();
    _homeController = HomeController();
  }

  void _handleLogout() {
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final userRole = widget.userRole ?? UserRole.personnel;
    final userName = widget.userName ?? AppStrings.homeGreeting;

    return MainScaffold(
      title: AppStrings.appName,
      appBar: HomeAppBar(
        userName: userName,
        notificationCount: 2,
        onNotificationTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No new notifications')),
          );
        },
      ),
      drawer: DrawerMenu(
        userName: userName,
        userRole: userRole,
        onLogout: _handleLogout,
      ),
      body: ChangeNotifierProvider.value(
        value: _homeController,
        child: Consumer<HomeController>(
          builder: (context, homeController, _) {
            return RefreshIndicator(
              onRefresh: homeController.refreshData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Stats Cards
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            title: AppStrings.homeStatsOnline,
                            value: homeController.onlineUserCount.toString(),
                            icon: Icons.people_outline,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            title: AppStrings.homeStatsChats,
                            value: homeController.totalChats.toString(),
                            icon: Icons.chat_outlined,
                            color: AppColors.accentBlue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Quick Actions
                    Text(
                      AppStrings.homeQuickActions,
                      style: AppTextStyles.titleSmall,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        // Scan QR (Personnel only)
                        if (userRole == UserRole.personnel)
                          Expanded(
                            child: _buildActionButton(
                              icon: Icons.qr_code_scanner_outlined,
                              label: AppStrings.homeScanQR,
                              onTap: () {
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.qrScan);
                              },
                            ),
                          ),

                        // Generate QR (Personnel only)
                        if (userRole == UserRole.personnel) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildActionButton(
                              icon: Icons.qr_code_outlined,
                              label: AppStrings.homeGenerateQR,
                              onTap: () {
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.qrDisplay);
                              },
                            ),
                          ),
                        ],

                        // Chat action (all roles)
                        if (userRole != UserRole.personnel ||
                            homeController.totalChats > 0) ...[
                          if (userRole == UserRole.personnel)
                            const SizedBox(width: 12),
                          Expanded(
                            child: _buildActionButton(
                              icon: Icons.chat_outlined,
                              label: 'Messages',
                              onTap: () {
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.chatList);
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Recent Chats Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppStrings.homeRecentChats,
                          style: AppTextStyles.titleSmall,
                        ),
                        if (homeController.recentChats.isNotEmpty)
                          GestureDetector(
                            onTap: () =>
                                Navigator.of(context).pushNamed(AppRoutes.chatList),
                            child: Text(
                              AppStrings.homeViewAll,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.accentBlue,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Recent Chats List
                    if (homeController.recentChats.isEmpty)
                      EmptyStateWidget(
                        title: 'No conversations yet',
                        icon: Icons.chat_outlined,
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount:
                            homeController.topRecentChats.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 16),
                        itemBuilder: (context, index) {
                          final chat =
                              homeController.topRecentChats[index];
                          return _buildChatTile(chat, context);
                        },
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Build stat card widget
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(icon, color: color, size: 20),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTextStyles.headline.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  /// Build action button widget
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.softShadowSmall,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.accentBlue, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTextStyles.captionMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Build chat tile widget
  Widget _buildChatTile(chatObject, BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushNamed(AppRoutes.chatScreen);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: ListTile(
          leading: AvatarWidget(
            name: chatObject.participantName,
            size: 44,
          ),
          title: Text(
            chatObject.participantName,
            style: AppTextStyles.titleSmall,
          ),
          subtitle: Text(
            chatObject.lastMessage,
            style: AppTextStyles.bodySecondary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: chatObject.unreadCount > 0
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatTime(chatObject.lastMessageTime),
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 4),
                    BadgeWidget(
                      label: chatObject.unreadCount.toString(),
                      backgroundColor: AppColors.error,
                      borderRadius: 8,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                    ),
                  ],
                )
              : Text(
                  _formatTime(chatObject.lastMessageTime),
                  style: AppTextStyles.caption,
                ),
        ),
      ),
    );
  }

  /// Format time string
  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
