import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/routes/app_routes.dart';
import '../../../shared/layouts/main_scaffold.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_textfield.dart';
import '../controllers/groups_controller.dart';

/// Group List Screen - Shows all user groups
class GroupListScreen extends StatefulWidget {
  const GroupListScreen({Key? key}) : super(key: key);

  @override
  State<GroupListScreen> createState() => _GroupListScreenState();
}

class _GroupListScreenState extends State<GroupListScreen> {
  late TextEditingController _searchController;
  String _filterType = 'all'; // all, family, official

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      title: 'Groups',
      appBar: CustomAppBar.standard(
        title: 'Groups',
        context: context,
        subtitle: 'View all your groups',
      ),
      body: Consumer<GroupsController>(
        builder: (context, groupsController, _) {
          // Filter groups based on search and type
          final filteredGroups = groupsController.groups
              .where((group) {
                final typeMatch = _filterType == 'all' ||
                    group.type == _filterType;
                final searchMatch = _searchController
                        .text
                        .isEmpty ||
                    group.name
                        .toLowerCase()
                        .contains(_searchController.text
                            .toLowerCase()) ||
                    group.description
                        .toLowerCase()
                        .contains(_searchController.text
                            .toLowerCase());
                return typeMatch && searchMatch;
              })
              .toList();

          return Column(
            children: [
              // Search box
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    CustomTextField(
                      controller: _searchController,
                      label: 'Search groups',
                      hint: 'Group name...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    const SizedBox(height: 12),
                    // Type filters
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip('all', 'All'),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            'family',
                            'Family',
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            'official',
                            'Official',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Groups list
              Expanded(
                child: filteredGroups.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.group_work,
                              size: 64,
                              color: AppColors.muted,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No groups found',
                              style:
                                  AppTextStyles.titleSmall
                                      .copyWith(
                                color: AppColors
                                    .secondary,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Padding(
                              padding: const EdgeInsets
                                  .symmetric(
                                horizontal: 32,
                              ),
                              child: CustomButton.gradient(
                                label:
                                    'Create Group',
                                onPressed: () {
                                  _showCreateGroupDialog(
                                    context,
                                    groupsController,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets
                            .symmetric(
                          horizontal: 12,
                        ),
                        itemCount:
                            filteredGroups.length,
                        itemBuilder:
                            (context, index) {
                          final group =
                              filteredGroups[index];

                          return _buildGroupCard(
                            context,
                            group,
                            groupsController,
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showCreateGroupDialog(
            context,
            Provider.of<GroupsController>(
              context,
              listen: false,
            ),
          );
        },
        label: const Text('New Group'),
        icon: const Icon(Icons.add),
        backgroundColor: AppColors.accentBlue,
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final isSelected = _filterType == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _filterType = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accentBlue
              : AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.accentBlue
                : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: isSelected
                ? Colors.white
                : AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildGroupCard(
    BuildContext context,
    var group,
    GroupsController groupsController,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () async {
            await groupsController
                .selectGroup(group.id);
            if (mounted) {
              Navigator.pushNamed(
                context,
                AppRoutes.groupChat,
                arguments: group.id,
              );
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border,
              ),
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                        children: [
                          Text(
                            group.name,
                            style: AppTextStyles
                                .titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow
                                .ellipsis,
                          ),
                          const SizedBox(
                            height: 2,
                          ),
                          Text(
                            group
                                .getLastActivityText(),
                            style:
                                AppTextStyles
                                    .caption
                                    .copyWith(
                              color: AppColors
                                  .secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets
                          .symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: group.isFamily
                            ? Colors.blue
                                .withOpacity(0.2)
                            : Colors.purple
                                .withOpacity(0.2),
                        borderRadius:
                            BorderRadius
                                .circular(
                          12,
                        ),
                      ),
                      child: Text(
                        group.type
                            .toUpperCase(),
                        style:
                            AppTextStyles
                                .caption
                                .copyWith(
                          color: group
                                  .isFamily
                              ? Colors.blue
                              : Colors.purple,
                          fontWeight:
                              FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Description
                Text(
                  group.description,
                  style:
                      AppTextStyles.bodySmall
                          .copyWith(
                    color: AppColors
                        .secondary,
                  ),
                  maxLines: 2,
                  overflow:
                      TextOverflow.ellipsis,
                ),

                const SizedBox(height: 8),

                // Stats
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.people,
                          size: 14,
                          color:
                              AppColors.muted,
                        ),
                        const SizedBox(
                          width: 4,
                        ),
                        Text(
                          '${group.memberCount} members',
                          style:
                              AppTextStyles
                                  .caption
                                  .copyWith(
                            color: AppColors
                                .secondary,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons
                              .chat_bubble_outline,
                          size: 14,
                          color:
                              AppColors.muted,
                        ),
                        const SizedBox(
                          width: 4,
                        ),
                        Text(
                          '${group.messages} msgs',
                          style:
                              AppTextStyles
                                  .caption
                                  .copyWith(
                            color: AppColors
                                .secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCreateGroupDialog(
    BuildContext context,
    GroupsController groupsController,
  ) {
    final nameController = TextEditingController();
    final descController =
        TextEditingController();
    String selectedType = 'family';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(
          'Create New Group',
          style: AppTextStyles.titleSmall,
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration:
                    InputDecoration(
                  labelText: 'Group Name',
                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius
                            .circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                minLines: 2,
                maxLines: 3,
                decoration:
                    InputDecoration(
                  labelText: 'Description',
                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius
                            .circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField(
                value: selectedType,
                items: [
                  DropdownMenuItem(
                    value: 'family',
                    child: Text('Family'),
                  ),
                  DropdownMenuItem(
                    value: 'official',
                    child: Text('Official'),
                  ),
                ].map((e) => e).toList(),
                onChanged: (value) {
                  selectedType = value ?? 'family';
                },
                decoration:
                    InputDecoration(
                  labelText: 'Group Type',
                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius
                            .circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              groupsController.createGroup(
                nameController.text,
                descController.text,
                selectedType,
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context)
                  .showSnackBar(
                const SnackBar(
                  content: Text(
                    'Group created successfully',
                  ),
                  duration: Duration(
                    seconds: 2,
                  ),
                ),
              );
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
