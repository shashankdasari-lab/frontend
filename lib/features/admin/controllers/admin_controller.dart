import 'package:flutter/foundation.dart';
import '../models/admin_models.dart';
import '../../../core/constants/app_strings.dart';

/// Admin Dashboard Statistics
class AdminStats {
  final int totalUsers;
  final int activeUsers;
  final int pendingApprovals;
  final int totalGroups;
  final int totalMessages;
  final DateTime lastUpdated;

  AdminStats({
    required this.totalUsers,
    required this.activeUsers,
    required this.pendingApprovals,
    required this.totalGroups,
    required this.totalMessages,
    required this.lastUpdated,
  });

  int get inactiveUsers => totalUsers - activeUsers;
}

/// Admin Controller - Manages admin dashboard and user approvals
class AdminController extends ChangeNotifier {
  List<AdminApprovalRequest> _pendingApprovals = [];
  List<AdminPersonnelRecord> _personnelRecords = [];
  List<AdminGroupRecord> _groupRecords = [];
  AdminStats? _stats;

  bool _isLoading = false;

  List<AdminApprovalRequest> get pendingApprovals => _pendingApprovals;
  List<AdminPersonnelRecord> get personnelRecords => _personnelRecords;
  List<AdminGroupRecord> get groupRecords => _groupRecords;
  AdminStats? get stats => _stats;
  bool get isLoading => _isLoading;

  AdminController() {
    _initializeDummyData();
  }

  void _initializeDummyData() {
    _isLoading = true;
    notifyListeners();

    Future.delayed(const Duration(seconds: 1), () {
      // Initialize pending approvals
      _pendingApprovals = List.generate(5, (index) {
        return AdminApprovalRequest(
          id: 'APR-${index + 1}',
          userName: AppStrings.dummyUserNames[index],
          userEmail: '${AppStrings.dummyUserNames[index].toLowerCase().replaceAll(' ', '')}@sentrix.com',
          userRole: index % 2 == 0 ? 'personnel' : 'dependent',
          requestedAt: DateTime.now().subtract(Duration(hours: index + 1)),
          status: 'pending',
          reason: 'New account registration',
        );
      });

      // Initialize personnel records
      _personnelRecords = List.generate(8, (index) {
        final person = AppStrings.dummyPersonnelList[index];
        return AdminPersonnelRecord(
          id: person['id'] ?? 'USR-${index + 1}',
          name: person['name'] ?? AppStrings.dummyUserNames[index],
          email: '${(person['name'] ?? AppStrings.dummyUserNames[index]).toLowerCase().replaceAll(' ', '')}@sentrix.com',
          role: person['role'] ?? 'personnel',
          status: person['status'] ?? 'active',
          joinedAt: DateTime.now().subtract(Duration(days: 30 + index)),
          isApproved: true,
          lastActive: DateTime.now().subtract(Duration(hours: (index + 1) * 2)),
        );
      });

      // Initialize group records
      _groupRecords = List.generate(4, (index) {
        return AdminGroupRecord(
          id: 'GRP-${index + 1}',
          name: AppStrings.dummyGroupNames[index],
          createdBy: AppStrings.dummyUserNames[0],
          memberCount: 5 + index * 2,
          createdAt: DateTime.now().subtract(Duration(days: 60 + index * 10)),
          lastActivityAt: DateTime.now().subtract(Duration(hours: 2 + index)),
          type: index % 2 == 0 ? 'family' : 'official',
          description: 'Group description here',
        );
      });

      // Initialize stats
      _stats = AdminStats(
        totalUsers: _personnelRecords.length + AppStrings.dummyUserNames.length,
        activeUsers: _personnelRecords.length,
        pendingApprovals: _pendingApprovals.length,
        totalGroups: _groupRecords.length,
        totalMessages: 1250,
        lastUpdated: DateTime.now(),
      );

      _isLoading = false;
      notifyListeners();
    });
  }

  /// Approve a pending user
  Future<bool> approveUser(String approvalRequestId) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    final requestIndex = _pendingApprovals
        .indexWhere((apr) => apr.id == approvalRequestId);

    if (requestIndex != -1) {
      final approval = _pendingApprovals[requestIndex];
      _pendingApprovals[requestIndex] = approval.copyWith(
        status: 'approved',
      );

      // Add to personnel records
      _personnelRecords.add(
        AdminPersonnelRecord(
          id: 'USR-${_personnelRecords.length + 1}',
          name: approval.userName,
          email: approval.userEmail,
          role: approval.userRole,
          status: 'active',
          joinedAt: DateTime.now(),
          isApproved: true,
          lastActive: DateTime.now(),
        ),
      );

      // Update stats
      if (_stats != null) {
        final newStats = AdminStats(
          totalUsers: _stats!.totalUsers,
          activeUsers: _stats!.activeUsers + 1,
          pendingApprovals: _stats!.pendingApprovals - 1,
          totalGroups: _stats!.totalGroups,
          totalMessages: _stats!.totalMessages,
          lastUpdated: DateTime.now(),
        );
        _stats = newStats;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  /// Reject a pending user
  Future<bool> rejectUser(String approvalRequestId, String reason) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    final requestIndex = _pendingApprovals
        .indexWhere((apr) => apr.id == approvalRequestId);

    if (requestIndex != -1) {
      final approval = _pendingApprovals[requestIndex];
      _pendingApprovals[requestIndex] = approval.copyWith(
        status: 'rejected',
        reason: reason,
      );

      // Update stats
      if (_stats != null) {
        final newStats = AdminStats(
          totalUsers: _stats!.totalUsers,
          activeUsers: _stats!.activeUsers,
          pendingApprovals: _stats!.pendingApprovals - 1,
          totalGroups: _stats!.totalGroups,
          totalMessages: _stats!.totalMessages,
          lastUpdated: DateTime.now(),
        );
        _stats = newStats;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  /// Suspend a personnel account
  Future<void> suspendPersonnel(String personnelId, String reason) async {
    final index = _personnelRecords
        .indexWhere((p) => p.id == personnelId);

    if (index != -1) {
      final record = _personnelRecords[index];
      _personnelRecords[index] = record.copyWith(
        status: 'suspended',
      );
      notifyListeners();
    }
  }

  /// Activate a suspended account
  Future<void> activatePersonnel(String personnelId) async {
    final index = _personnelRecords
        .indexWhere((p) => p.id == personnelId);

    if (index != -1) {
      final record = _personnelRecords[index];
      _personnelRecords[index] = record.copyWith(
        status: 'active',
      );
      notifyListeners();
    }
  }

  /// Get detailed user info
  AdminPersonnelRecord? getPersonnelDetails(String personnelId) {
    try {
      return _personnelRecords
          .firstWhere((p) => p.id == personnelId);
    } catch (e) {
      return null;
    }
  }

  /// Get approval request details
  AdminApprovalRequest? getApprovalDetails(String approvalId) {
    try {
      return _pendingApprovals
          .firstWhere((apr) => apr.id == approvalId);
    } catch (e) {
      return null;
    }
  }

  /// Get group details
  AdminGroupRecord? getGroupDetails(String groupId) {
    try {
      return _groupRecords
          .firstWhere((g) => g.id == groupId);
    } catch (e) {
      return null;
    }
  }

  /// Search personnel by name or email
  List<AdminPersonnelRecord> searchPersonnel(String query) {
    final q = query.toLowerCase();
    return _personnelRecords
        .where((p) =>
            p.name.toLowerCase().contains(q) ||
            p.email.toLowerCase().contains(q))
        .toList();
  }

  /// Get pending approvals count
  int getPendingApprovalsCount() {
    return _pendingApprovals
        .where((apr) => apr.status == 'pending')
        .length;
  }

  /// Get active personnel count
  int getActivePersonnelCount() {
    return _personnelRecords
        .where((p) => p.status == 'active')
        .length;
  }

  /// Refresh admin data
  Future<void> refreshAdminData() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    _stats = AdminStats(
      totalUsers: _personnelRecords.length,
      activeUsers: getActivePersonnelCount(),
      pendingApprovals: getPendingApprovalsCount(),
      totalGroups: _groupRecords.length,
      totalMessages: 1250,
      lastUpdated: DateTime.now(),
    );

    _isLoading = false;
    notifyListeners();
  }

  /// Export admin report
  String exportAdminReport() {
    final buffer = StringBuffer();
    buffer.writeln('SENTRIX Admin Report');
    buffer.writeln('Generated: ${DateTime.now()}');
    buffer.writeln('===========================================');

    buffer.writeln('\nSTATISTICS:');
    if (_stats != null) {
      buffer.writeln('Total Users: ${_stats!.totalUsers}');
      buffer.writeln('Active Users: ${_stats!.activeUsers}');
      buffer.writeln('Pending Approvals: ${_stats!.pendingApprovals}');
      buffer.writeln('Total Groups: ${_stats!.totalGroups}');
      buffer.writeln('Total Messages: ${_stats!.totalMessages}');
    }

    buffer.writeln('\nPENDING APPROVALS:');
    for (var approval in _pendingApprovals) {
      buffer.writeln('- ${approval.userName} (${approval.userEmail})');
    }

    buffer.writeln('\nPERSONNEL RECORDS:');
    for (var personnel in _personnelRecords) {
      buffer.writeln('- ${personnel.name} (${personnel.status})');
    }

    return buffer.toString();
  }
}
