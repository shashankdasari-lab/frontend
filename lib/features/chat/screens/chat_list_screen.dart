import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/routes/app_routes.dart';
import '../../../models/chat_model.dart';
import '../controllers/chat_controller.dart';
import '../widgets/chat_tile.dart';
import '../../../shared/layouts/main_scaffold.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/custom_textfield.dart';
import '../../../shared/widgets/empty_state_widget.dart';

/// Chat List Screen - Main chat conversations screen
class ChatListScreen extends StatefulWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  late TextEditingController _searchController;
  List<Chat>? _filteredChats;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchController.addListener(_filterChats);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterChats() {
    final chatController =
        Provider.of<ChatController>(context, listen: false);
    final query = _searchController.text.toLowerCase().trim();

    setState(() {
      if (query.isEmpty) {
        _filteredChats = null;
      } else {
        _filteredChats = chatController.chats
            .where((chat) =>
                chat.participantName.toLowerCase().contains(query) ||
                chat.lastMessage.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      title: 'Messages',
      appBar: CustomAppBar.standard(
        title: 'Messages',
        context: context,
        subtitle: 'Tap to open conversation',
      ),
      body: Consumer<ChatController>(
        builder: (context, chatController, _) {
          final chats =
              _filteredChats ?? chatController.chats;

          return Column(
            children: [
              // Search box
              Padding(
                padding: const EdgeInsets.all(12),
                child: CustomTextField(
                  controller: _searchController,
                  label: 'Search conversations',
                  hint: 'Name or message...',
                  prefixIcon: Icon(Icons.search),
                  onChanged: (_) => _filterChats(),
                ),
              ),

              // Chat list
              Expanded(
                child: chats.isEmpty
                    ? EmptyStateWidget.noResults(
                        context,
                        title: _searchController.text.isNotEmpty
                            ? 'No matches found'
                            : 'No conversations yet',
                        message: _searchController.text.isNotEmpty
                            ? 'Try searching for a different name'
                            : 'Start a new conversation',
                      )
                    : RefreshIndicator(
                        onRefresh: _onRefresh,
                        color: AppColors.accentBlue,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: chats.length,
                          itemBuilder: (context, index) {
                            final chat = chats[index];

                            return ChatTile(
                              chat: chat,
                              onTap: () {
                                chatController.selectChat(chat.id);
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.chatScreen,
                                  arguments: chat.id,
                                );
                              },
                              onLongPress: () {
                                _showChatOptions(context, chat);
                              },
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showChatOptions(BuildContext context, Chat chat) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            // Chat title
            Text(
              chat.participantName,
              style: AppTextStyles.titleSmall,
            ),
            const SizedBox(height: 20),

            // Mute option
            _buildOptionTile(
              icon: chat.isMuted ? Icons.volume_up : Icons.volume_off,
              label: chat.isMuted ? 'Unmute' : 'Mute',
              onTap: () {
                final controller =
                    Provider.of<ChatController>(context, listen: false);
                if (chat.isMuted) {
                  controller.unmuteChat(chat.id);
                } else {
                  controller.muteChat(chat.id);
                }
                Navigator.pop(context);
              },
            ),

            // Delete option
            _buildOptionTile(
              icon: Icons.delete_outline,
              label: 'Delete conversation',
              isDestructive: true,
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(context, chat);
              },
            ),

            const SizedBox(height: 12),

            // Cancel button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.background,
                  foregroundColor: AppColors.primary,
                  elevation: 0,
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Chat chat) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(
          'Delete conversation?',
          style: AppTextStyles.titleSmall,
        ),
        content: Text(
          'This will permanently delete your chat history with ${chat.participantName}.',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final controller =
                  Provider.of<ChatController>(context, listen: false);
              controller.deleteChat(chat.id);
              Navigator.pop(context);
            },
            child: const Text(
              'Delete',
              style: TextStyle(
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : AppColors.primary,
      ),
      title: Text(
        label,
        style: AppTextStyles.body.copyWith(
          color: isDestructive ? Colors.red : AppColors.primary,
        ),
      ),
      onTap: onTap,
    );
  }
}

/// Archived Chats Screen
class ArchivedChatsScreen extends StatelessWidget {
  const ArchivedChatsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      title: 'Archived',
      appBar: CustomAppBar.standard(
        title: 'Archived',
        context: context,
      ),
      body: EmptyStateWidget.noResults(
        context,
        title: 'No archived conversations',
        message: 'Archive conversations to keep your inbox clean',
      ),
    );
  }
}
