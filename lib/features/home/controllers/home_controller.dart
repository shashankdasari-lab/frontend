import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/chat_model.dart';

/// Home Controller - Manages home screen data
class HomeController extends ChangeNotifier {
  late List<Chat> _recentChats;
  int _onlineUserCount = 5;
  int _totalChats = 12;

  HomeController() {
    _initializeDummyData();
  }

  void _initializeDummyData() {
    // Generate dummy chats
    _recentChats = [];
    final now = DateTime.now();

    for (int i = 0; i < 10; i++) {
      final userName = AppStrings.dummyUserNames[i % AppStrings.dummyUserNames.length];
      final message = AppStrings.dummyChatMessages[i % AppStrings.dummyChatMessages.length];

      _recentChats.add(
        Chat(
          id: 'chat_$i',
          participantId: 'user_$i',
          participantName: userName,
          lastMessage: message,
          lastMessageTime: now.subtract(Duration(hours: i)),
          unreadCount: i % 3 == 0 ? i + 1 : 0, // Some chats have unread messages
        ),
      );
    }

    // Sort by last message time (most recent first)
    _recentChats.sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
  }

  // Getters
  List<Chat> get recentChats => _recentChats;
  int get onlineUserCount => _onlineUserCount;
  int get totalChats => _totalChats;
  List<Chat> get topRecentChats => _recentChats.take(3).toList();

  // Methods
  Future<void> refreshData() async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));
    _initializeDummyData();
    notifyListeners();
  }

  void updateOnlineUsers(int count) {
    _onlineUserCount = count;
    notifyListeners();
  }

  void updateTotalChats(int count) {
    _totalChats = count;
    notifyListeners();
  }
}
