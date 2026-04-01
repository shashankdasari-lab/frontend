import 'package:flutter/foundation.dart';
import '../models/group_models.dart';
import '../../../core/constants/app_strings.dart';

/// Groups Controller - Manages groups and group memberships
class GroupsController extends ChangeNotifier {
  List<GroupModel> _groups = [];
  List<GroupMember> _currentGroupMembers = [];
  String? _selectedGroupId;

  bool _isLoading = false;

  List<GroupModel> get groups => _groups;
  List<GroupMember> get currentGroupMembers =>
      _currentGroupMembers;
  String? get selectedGroupId => _selectedGroupId;
  bool get isLoading => _isLoading;

  GroupsController() {
    _initializeDummyData();
  }

  void _initializeDummyData() {
    _isLoading = true;
    notifyListeners();

    Future.delayed(const Duration(seconds: 1), () {
      // Create dummy groups
      _groups = List.generate(4, (index) {
        final groupName = AppStrings.dummyGroupNames[index];
        return GroupModel(
          id: 'GRP-${index + 1}',
          name: groupName,
          description: '$groupName is a ${index % 2 == 0 ? 'family' : 'official'} group',
          type: index % 2 == 0 ? 'family' : 'official',
          createdBy: AppStrings.dummyUserNames[0],
          createdAt: DateTime.now().subtract(Duration(days: 30 + index * 10)),
          memberCount: 5 + index * 2,
          messages: 50 + index * 20,
          lastActivity: DateTime.now().subtract(Duration(hours: 2 + index)),
          isAdmin: true,
          isMuted: false,
        );
      });

      _isLoading = false;
      notifyListeners();
    });
  }

  /// Select a group and load its members
  Future<void> selectGroup(String groupId) async {
    _selectedGroupId = groupId;
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    // Generate dummy members
    _currentGroupMembers = List.generate(6, (index) {
      return GroupMember(
        id: 'USR-${index + 1}',
        name: AppStrings.dummyUserNames[index % AppStrings.dummyUserNames.length],
        email: '${AppStrings.dummyUserNames[index % AppStrings.dummyUserNames.length].toLowerCase().replaceAll(' ', '')}@sentrix.com',
        role: index == 0 ? 'admin' : 'member',
        joinedAt: DateTime.now().subtract(Duration(days: 15 + index)),
        avatar: null,
        status: index % 3 == 0 ? 'online' : 'offline',
      );
    });

    _isLoading = false;
    notifyListeners();
  }

  /// Create new group
  Future<void> createGroup(String name, String description, String type) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    final newGroup = GroupModel(
      id: 'GRP-${_groups.length + 1}',
      name: name,
      description: description,
      type: type,
      createdBy: 'Current User', // Would be actual user in real app
      createdAt: DateTime.now(),
      memberCount: 1,
      messages: 0,
      lastActivity: DateTime.now(),
      isAdmin: true,
      isMuted: false,
    );

    _groups.add(newGroup);
    _isLoading = false;
    notifyListeners();
  }

  /// Add member to group
  Future<void> addMemberToGroup(String groupId, String memberId) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    final groupIndex = _groups.indexWhere((g) => g.id == groupId);
    if (groupIndex != -1) {
      final group = _groups[groupIndex];
      _groups[groupIndex] = group.copyWith(
        memberCount: group.memberCount + 1,
      );

      // If this is the selected group, add to members
      if (groupId == _selectedGroupId) {
        _currentGroupMembers.add(
          GroupMember(
            id: memberId,
            name: 'New Member',
            email: 'member@sentrix.com',
            role: 'member',
            joinedAt: DateTime.now(),
            avatar: null,
            status: 'offline',
          ),
        );
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Remove member from group
  Future<void> removeMemberFromGroup(
    String groupId,
    String memberId,
  ) async {
    final groupIndex = _groups.indexWhere((g) => g.id == groupId);
    if (groupIndex != -1) {
      final group = _groups[groupIndex];
      if (group.memberCount > 0) {
        _groups[groupIndex] = group.copyWith(
          memberCount: group.memberCount - 1,
        );
      }

      // If this is the selected group, remove from members
      if (groupId == _selectedGroupId) {
        _currentGroupMembers
            .removeWhere((m) => m.id == memberId);
      }
    }

    notifyListeners();
  }

  /// Leave group
  Future<void> leaveGroup(String groupId) async {
    _groups.removeWhere((g) => g.id == groupId);

    if (_selectedGroupId == groupId) {
      _selectedGroupId = null;
      _currentGroupMembers.clear();
    }

    notifyListeners();
  }

  /// Delete group (admin only)
  Future<void> deleteGroup(String groupId) async {
    _groups.removeWhere((g) => g.id == groupId);

    if (_selectedGroupId == groupId) {
      _selectedGroupId = null;
      _currentGroupMembers.clear();
    }

    notifyListeners();
  }

  /// Mute group notifications
  void muteGroup(String groupId) {
    final index = _groups.indexWhere((g) => g.id == groupId);
    if (index != -1) {
      final group = _groups[index];
      _groups[index] = group.copyWith(isMuted: true);
      notifyListeners();
    }
  }

  /// Unmute group notifications
  void unmuteGroup(String groupId) {
    final index = _groups.indexWhere((g) => g.id == groupId);
    if (index != -1) {
      final group = _groups[index];
      _groups[index] = group.copyWith(isMuted: false);
      notifyListeners();
    }
  }

  /// Search groups
  List<GroupModel> searchGroups(String query) {
    final q = query.toLowerCase();
    return _groups
        .where((g) =>
            g.name.toLowerCase().contains(q) ||
            g.description.toLowerCase().contains(q))
        .toList();
  }

  /// Get group details
  GroupModel? getGroupDetails(String groupId) {
    try {
      return _groups.firstWhere((g) => g.id == groupId);
    } catch (e) {
      return null;
    }
  }

  /// Update group info
  Future<void> updateGroup(String groupId, String name, String description) async {
    final index = _groups.indexWhere((g) => g.id == groupId);
    if (index != -1) {
      final group = _groups[index];
      _groups[index] = group.copyWith(
        name: name,
        description: description,
      );
      notifyListeners();
    }
  }
}
