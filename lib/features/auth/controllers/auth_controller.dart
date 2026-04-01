import 'package:flutter/material.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/user_model.dart';
import '../models/auth_state.dart';

/// Auth Controller - Manages authentication flow and state
class AuthController extends ChangeNotifier {
  AuthState _state = AuthState();
  AuthState get state => _state;

  // Dummy test credentials
  static const Map<String, Map<String, dynamic>> dummyUsers = {
    AppStrings.dummyEmailPersonnel: {
      'id': 'user_001',
      'name': 'Raj Kumar',
      'email': AppStrings.dummyEmailPersonnel,
      'role': 'personnel',
    },
    AppStrings.dummyEmailDependent: {
      'id': 'user_002',
      'name': 'Priya Singh',
      'email': AppStrings.dummyEmailDependent,
      'role': 'dependent',
    },
    AppStrings.dummyEmailAdmin: {
      'id': 'user_003',
      'name': 'Admin User',
      'email': AppStrings.dummyEmailAdmin,
      'role': 'admin',
    },
  };

  AuthController() {
    // Initialize with splash screen
    _state = AuthState(currentStep: AuthStep.splash);
  }

  /// Update state
  void _updateState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  /// Login with email and password
  Future<void> login(String email, String password) async {
    try {
      _updateState(_state.copyWith(
        isLoading: true,
        error: null,
        currentStep: AuthStep.login,
      ));

      // Simulate API call with delay
      await Future.delayed(const Duration(seconds: 2));

      // Validate credentials (dummy validation - any password works)
      if (!dummyUsers.containsKey(email)) {
        _updateState(_state.copyWith(
          isLoading: false,
          error: 'Invalid email address',
        ));
        return;
      }

      if (email.isEmpty || password.isEmpty) {
        _updateState(_state.copyWith(
          isLoading: false,
          error: 'Email and password are required',
        ));
        return;
      }

      // Create user from dummy data
      final userData = dummyUsers[email]!;
      final user = User(
        id: userData['id'] as String,
        name: userData['name'] as String,
        email: userData['email'] as String,
        role: UserRoleExtension.fromString(userData['role'] as String),
        status: UserStatus.online,
        isApproved: false, // Will need approval
        createdAt: DateTime.now(),
      );

      _updateState(_state.copyWith(
        isLoading: false,
        user: user,
        currentStep: AuthStep.deviceVerify,
      ));
    } catch (e) {
      _updateState(_state.copyWith(
        isLoading: false,
        error: 'Login failed: ${e.toString()}',
        currentStep: AuthStep.login,
      ));
    }
  }

  /// Quick login for testing (all roles)
  Future<void> quickLogin(UserRole role) async {
    String email;
    switch (role) {
      case UserRole.personnel:
        email = AppStrings.dummyEmailPersonnel;
        break;
      case UserRole.dependent:
        email = AppStrings.dummyEmailDependent;
        break;
      case UserRole.admin:
        email = AppStrings.dummyEmailAdmin;
        break;
    }
    await login(email, AppStrings.dummyPassword);
  }

  /// Verify device
  Future<void> verifyDevice() async {
    try {
      _updateState(_state.copyWith(
        isLoading: true,
        error: null,
        currentStep: AuthStep.deviceVerify,
      ));

      // Simulate device verification with delay
      await Future.delayed(const Duration(seconds: 2));

      // Generate dummy device code
      final deviceCode = 'SEN-${DateTime.now().millisecondsSinceEpoch.toString().substring(7, 11)}-XY1Z';

      _updateState(_state.copyWith(
        isLoading: false,
        deviceCode: deviceCode,
        currentStep: AuthStep.faceAuth,
      ));
    } catch (e) {
      _updateState(_state.copyWith(
        isLoading: false,
        error: 'Device verification failed: ${e.toString()}',
      ));
    }
  }

  /// Verify face
  Future<void> verifyFace() async {
    try {
      _updateState(_state.copyWith(
        isLoading: true,
        faceStatus: 'scanning',
        error: null,
        currentStep: AuthStep.faceAuth,
      ));

      // Simulate face detection with delay
      await Future.delayed(const Duration(seconds: 2));

      _updateState(_state.copyWith(
        isLoading: false,
        faceStatus: 'recognized',
        currentStep: AuthStep.pendingApproval,
      ));
    } catch (e) {
      _updateState(_state.copyWith(
        isLoading: false,
        faceStatus: 'failed',
        error: 'Face recognition failed: ${e.toString()}',
      ));
    }
  }

  /// Check if account is approved
  Future<void> checkApproval() async {
    try {
      if (_state.user == null) {
        _updateState(_state.copyWith(error: 'No user to check approval'));
        return;
      }

      _updateState(_state.copyWith(
        isLoading: true,
        error: null,
        approvalCheckCount: (_state.approvalCheckCount ?? 0) + 1,
      ));

      // Simulate checking approval status
      await Future.delayed(const Duration(seconds: 2));

      // Dummy: Auto-approve after a few checks (for demo)
      final isApproved = (_state.approvalCheckCount ?? 0) >= 3;

      if (isApproved) {
        _updateState(_state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          user: _state.user!.copyWith(isApproved: true),
          currentStep: AuthStep.home,
        ));
      } else {
        _updateState(_state.copyWith(
          isLoading: false,
          currentStep: AuthStep.pendingApproval,
        ));
      }
    } catch (e) {
      _updateState(_state.copyWith(
        isLoading: false,
        error: 'Approval check failed: ${e.toString()}',
      ));
    }
  }

  /// Auto-advance from pending approval after timeout (for demo)
  Future<void> autoApproveDummy() async {
    // Simulate auto-approval after 5 seconds
    await Future.delayed(const Duration(seconds: 5));

    if (_state.currentStep == AuthStep.pendingApproval && _state.user != null) {
      _updateState(_state.copyWith(
        isAuthenticated: true,
        user: _state.user!.copyWith(isApproved: true),
        currentStep: AuthStep.home,
      ));
    }
  }

  /// Logout
  void logout() {
    _updateState(AuthState(currentStep: AuthStep.splash));
  }

  /// Reset to login screen
  void resetToLogin() {
    _updateState(AuthState(currentStep: AuthStep.login));
  }

  /// Reset auth error
  void clearError() {
    _updateState(_state.copyWith(error: null));
  }

  /// Get current user
  User? get currentUser => _state.user;

  /// Check if authenticated
  bool get isAuthenticated => _state.isAuthenticated;

  /// Check if user is admin
  bool get isAdmin => _state.user?.role == UserRole.admin;

  /// Check if user is personnel
  bool get isPersonnel => _state.user?.role == UserRole.personnel;

  /// Check if user is dependent
  bool get isDependent => _state.user?.role == UserRole.dependent;
}
