import 'package:flutter/material.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/chat_model.dart';
import '../../../models/message_model.dart';

/// Chat Controller - Manages chat data and messaging
class ChatController extends ChangeNotifier {
  late List<Chat> _chats;
  late Map<String, List<Message>> _messagesPerChat;
  String? _currentChatId;

  ChatController() {
    _initializeDummyData();
  }

  void _initializeDummyData() {
    _chats = [];
    _messagesPerChat = {};
    final now = DateTime.now();

    // Generate dummy chats (10 conversations)
    for (int i = 0; i < 10; i++) {
      final userName = AppStrings.dummyUserNames[i % AppStrings.dummyUserNames.length];
      final message = AppStrings.dummyChatMessages[i % AppStrings.dummyChatMessages.length];
      final chatId = 'chat_$i';

      _chats.add(
        Chat(
          id: chatId,
          participantId: 'user_$i',
          participantName: userName,
          lastMessage: message,
          lastMessageTime: now.subtract(Duration(hours: i)),
          unreadCount: i % 3 == 0 ? i + 1 : 0,
        ),
      );

      // Generate dummy messages for each chat (20 messages)
      _messagesPerChat[chatId] = _generateMessagesForChat(chatId, userName, i);
    }

    // Sort chats by last message time
    _chats.sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
  }

  /// Generate dummy messages for a specific chat
  List<Message> _generateMessagesForChat(String chatId, String participantName, int index) {
    final messages = <Message>[];
    var messageTime = DateTime.now().subtract(Duration(hours: 24));

    for (int i = 0; i < 20; i++) {
      final isSent = i % 2 == 0;
      final messageText = AppStrings.dummyChatMessages[i % AppStrings.dummyChatMessages.length];

      messages.add(
        Message(
          id: '${chatId}_msg_$i',
          senderId: isSent ? 'current_user' : 'user_$index',
          senderName: isSent ? 'You' : participantName,
          text: messageText,
          timestamp: messageTime,
          isRead: true,
          type: isSent ? MessageType.sent : MessageType.received,
        ),
      );

      messageTime = messageTime.add(const Duration(minutes: 5));
    }

    return messages;
  }

  // Getters
  List<Chat> get chats => _chats;
  String? get currentChatId => _currentChatId;
  Chat? get currentChat => _currentChatId != null
      ? _chats.firstWhere((c) => c.id == _currentChatId, orElse: () => _chats.first)
      : null;

  List<Message> getMessages(String chatId) {
    return _messagesPerChat[chatId] ?? [];
  }

  // Methods
  void selectChat(String chatId) {
    _currentChatId = chatId;
    // Mark as read
    final chatIndex = _chats.indexWhere((c) => c.id == chatId);
    if (chatIndex != -1) {
      _chats[chatIndex] = _chats[chatIndex].copyWith(unreadCount: 0);
    }
    notifyListeners();
  }

  Future<void> sendMessage(String chatId, String messageText) async {
    if (messageText.isEmpty) return;

    // Add message to local list
    final newMessage = Message(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderId: 'current_user',
      senderName: 'You',
      text: messageText,
      timestamp: DateTime.now(),
      isRead: false,
      type: MessageType.sent,
    );

    _messagesPerChat[chatId]?.add(newMessage);

    // Update chat's last message
    final chatIndex = _chats.indexWhere((c) => c.id == chatId);
    if (chatIndex != -1) {
      _chats[chatIndex] = _chats[chatIndex].copyWith(
        lastMessage: messageText,
        lastMessageTime: DateTime.now(),
      );
      // Move chat to top
      final chat = _chats.removeAt(chatIndex);
      _chats.insert(0, chat);
    }

    notifyListeners();

    // Simulate API call and receive message after delay
    await Future.delayed(const Duration(seconds: 2));

    // Simulate receiving a reply
    if (_messagesPerChat[chatId] != null) {
      final replyMessage = Message(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        senderId: 'user_other',
        senderName: currentChat?.participantName ?? 'User',
        text: 'Thanks for your message!',
        timestamp: DateTime.now(),
        isRead: false,
        type: MessageType.received,
      );

      _messagesPerChat[chatId]!.add(replyMessage);
      notifyListeners();
    }
  }

  Future<void> loadChats() async {
    // Simulate loading chats from API
    await Future.delayed(const Duration(seconds: 1));
    notifyListeners();
  }

  Future<void> deleteChat(String chatId) async {
    _chats.removeWhere((c) => c.id == chatId);
    _messagesPerChat.remove(chatId);
    notifyListeners();
  }

  void markChatAsRead(String chatId) {
    final index = _chats.indexWhere((c) => c.id == chatId);
    if (index != -1) {
      _chats[index] = _chats[index].copyWith(unreadCount: 0);
      notifyListeners();
    }
  }

  void muteChat(String chatId) {
    final index = _chats.indexWhere((c) => c.id == chatId);
    if (index != -1) {
      _chats[index] = _chats[index].copyWith(
        isMuted: true,
        status: ChatStatus.muted,
      );
      notifyListeners();
    }
  }

  void unmuteChat(String chatId) {
    final index = _chats.indexWhere((c) => c.id == chatId);
    if (index != -1) {
      _chats[index] = _chats[index].copyWith(
        isMuted: false,
        status: ChatStatus.active,
      );
      notifyListeners();
    }
  }
}
