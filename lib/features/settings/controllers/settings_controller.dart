import 'package:flutter/foundation.dart';

class SettingsController extends ChangeNotifier {
  // Notification Settings
  bool _notificationsEnabled = true;
  bool _messageNotifications = true;
  bool _groupNotifications = true;
  bool _systemNotifications = true;
  String _notificationSound = 'default';

  // Privacy Settings
  bool _onlineStatus = true;
  bool _readReceipts = true;
  bool _lastSeenVisible = true;
  bool _allowGroupInvites = true;
  String _blockedUsers = '';

  // Theme Settings
  bool _darkMode = false;
  String _fontSize = 'medium'; // small, medium, large

  // Security Settings
  bool _biometricAuth = false;
  bool _twoFactorAuth = false;
  bool _loginNotifications = true;

  // Account Settings
  String _userName = 'John Doe';
  String _email = 'john.doe@defense.mil';
  String _phone = '+1-555-0100';
  String _role = 'Personnel';

  // Activity Settings
  bool _trackActivity = true;
  bool _shareLocation = false;
  int _autoLogoutMinutes = 30;

  // Getters
  bool get notificationsEnabled => _notificationsEnabled;
  bool get messageNotifications => _messageNotifications;
  bool get groupNotifications => _groupNotifications;
  bool get systemNotifications => _systemNotifications;
  String get notificationSound => _notificationSound;

  bool get onlineStatus => _onlineStatus;
  bool get readReceipts => _readReceipts;
  bool get lastSeenVisible => _lastSeenVisible;
  bool get allowGroupInvites => _allowGroupInvites;
  String get blockedUsers => _blockedUsers;

  bool get darkMode => _darkMode;
  String get fontSize => _fontSize;

  bool get biometricAuth => _biometricAuth;
  bool get twoFactorAuth => _twoFactorAuth;
  bool get loginNotifications => _loginNotifications;

  String get userName => _userName;
  String get email => _email;
  String get phone => _phone;
  String get role => _role;

  bool get trackActivity => _trackActivity;
  bool get shareLocation => _shareLocation;
  int get autoLogoutMinutes => _autoLogoutMinutes;

  // Setters with notifications
  Future<void> setNotificationsEnabled(bool value) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _notificationsEnabled = value;
    notifyListeners();
  }

  Future<void> setMessageNotifications(bool value) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _messageNotifications = value;
    notifyListeners();
  }

  Future<void> setGroupNotifications(bool value) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _groupNotifications = value;
    notifyListeners();
  }

  Future<void> setSystemNotifications(bool value) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _systemNotifications = value;
    notifyListeners();
  }

  Future<void> setNotificationSound(String sound) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _notificationSound = sound;
    notifyListeners();
  }

  Future<void> setOnlineStatus(bool value) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _onlineStatus = value;
    notifyListeners();
  }

  Future<void> setReadReceipts(bool value) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _readReceipts = value;
    notifyListeners();
  }

  Future<void> setLastSeenVisible(bool value) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _lastSeenVisible = value;
    notifyListeners();
  }

  Future<void> setAllowGroupInvites(bool value) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _allowGroupInvites = value;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _darkMode = value;
    notifyListeners();
  }

  Future<void> setFontSize(String size) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _fontSize = size;
    notifyListeners();
  }

  Future<void> setBiometricAuth(bool value) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _biometricAuth = value;
    notifyListeners();
  }

  Future<void> setTwoFactorAuth(bool value) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _twoFactorAuth = value;
    notifyListeners();
  }

  Future<void> setLoginNotifications(bool value) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _loginNotifications = value;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    _userName = name;
    _email = email;
    _phone = phone;
    notifyListeners();
  }

  Future<void> setTrackActivity(bool value) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _trackActivity = value;
    notifyListeners();
  }

  Future<void> setShareLocation(bool value) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _shareLocation = value;
    notifyListeners();
  }

  Future<void> setAutoLogout(int minutes) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _autoLogoutMinutes = minutes;
    notifyListeners();
  }

  Future<void> addBlockedUser(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _blockedUsers = _blockedUsers.isEmpty
        ? userId
        : '$_blockedUsers,$userId';
    notifyListeners();
  }

  Future<void> removeBlockedUser(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final users = _blockedUsers.split(',');
    users.remove(userId);
    _blockedUsers = users.join(',');
    notifyListeners();
  }

  List<String> getBlockedUsersList() {
    return _blockedUsers.isEmpty ? [] : _blockedUsers.split(',');
  }

  Future<void> resetToDefaults() async {
    await Future.delayed(const Duration(seconds: 1));
    _notificationsEnabled = true;
    _messageNotifications = true;
    _groupNotifications = true;
    _systemNotifications = true;
    _notificationSound = 'default';
    _onlineStatus = true;
    _readReceipts = true;
    _lastSeenVisible = true;
    _allowGroupInvites = true;
    _darkMode = false;
    _fontSize = 'medium';
    _trackActivity = true;
    _shareLocation = false;
    _autoLogoutMinutes = 30;
    notifyListeners();
  }
}
