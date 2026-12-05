import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/admin_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/api_client.dart';
import '../../../core/providers/admin_users_provider.dart';

class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  String _searchQuery = '';
  String _roleFilter = 'All';

  final _roleOptions = ['All', 'Student', 'Moderator', 'Lecturer'];

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final padding = Responsive.getPadding(context);
    final spacing = Responsive.getSpacing(context);
    final usersAsync = ref.watch(adminUsersProvider);

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PageHeader(
            title: 'Users',
            subtitle: 'Manage all registered users',
            isMobile: isMobile,
          ),
          SizedBox(height: spacing + 12),
          // Toolbar
          if (isMobile)
            Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search…',
                    prefixIcon: const Icon(Icons.search, size: 18),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    isDense: true,
                  ),
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  value: _roleFilter,
                  isExpanded: true,
                  items: _roleOptions
                      .map((r) => DropdownMenuItem(
                          value: r,
                          child: Text(r, style: const TextStyle(fontSize: 12))))
                      .toList(),
                  onChanged: (v) => setState(() => _roleFilter = v ?? 'All'),
                  underline: Container(),
                  style: const TextStyle(
                      fontSize: 12, color: AdminColors.grey800),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search by name or email…',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: spacing),
                DropdownButton<String>(
                  value: _roleFilter,
                  items: _roleOptions
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) => setState(() => _roleFilter = v ?? 'All'),
                  underline: const SizedBox(),
                ),
              ],
            ),
          SizedBox(height: spacing + 8),
          Expanded(
            child: usersAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: AdminColors.error),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load users. Please try again.',
                      style: TextStyle(
                        color: AdminColors.error,
                        fontFamily: 'Nunito',
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    TextButton.icon(
                      onPressed: () => ref.invalidate(adminUsersProvider),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry',
                          style: TextStyle(fontFamily: 'Nunito')),
                    ),
                  ],
                ),
              ),
              data: (users) {
                final filtered = users.where((u) {
                  if (u.role.toLowerCase() == 'admin') return false;
                  final matchSearch = _searchQuery.isEmpty ||
                      u.fullName
                          .toLowerCase()
                          .contains(_searchQuery.toLowerCase()) ||
                      u.email
                          .toLowerCase()
                          .contains(_searchQuery.toLowerCase());
                  final matchRole = _roleFilter == 'All' ||
                      u.role.toLowerCase() ==
                          _roleFilter.toLowerCase();
                  return matchSearch && matchRole;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No users found.'));
                }

                return Card(
                  child: isMobile
                      ? ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final u = filtered[index];
                            final isSuspended = !u.isActive;
                            final roleDisplay = _capitalize(u.role);
                            return Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              u.fullName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13,
                                              ),
                                              overflow:
                                                  TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              u.email,
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color:
                                                      AdminColors.grey600),
                                              overflow:
                                                  TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      _RoleChip(
                                          role: roleDisplay,
                                          isMobile: true),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Wrap(
                                        spacing: 4,
                                        children: [
                                          _StatusChip(
                                              status: isSuspended
                                                  ? 'Suspended'
                                                  : 'Active',
                                              isMobile: true),
                                          if (u.academicLevel != null)
                                            Text(
                                              u.academicLevel!,
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color:
                                                      AdminColors.grey600),
                                            ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: Icon(
                                              isSuspended
                                                  ? Icons
                                                      .check_circle_outline
                                                  : Icons.block,
                                              size: 16,
                                              color: isSuspended
                                                  ? AdminColors.success
                                                  : AdminColors.warning,
                                            ),
                                            onPressed: () =>
                                                _toggleSuspend(u),
                                            padding: EdgeInsets.zero,
                                            constraints:
                                                const BoxConstraints(
                                              minWidth: 32,
                                              minHeight: 32,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                                Icons.more_vert,
                                                size: 16),
                                            onPressed: () =>
                                                _showChangeRoleDialog(u),
                                            padding: EdgeInsets.zero,
                                            constraints:
                                                const BoxConstraints(
                                              minWidth: 32,
                                              minHeight: 32,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(
                                const Color(0xFFF9FAFB)),
                            columns: const [
                              DataColumn(label: Text('Name')),
                              DataColumn(label: Text('Email')),
                              DataColumn(label: Text('Role')),
                              DataColumn(label: Text('Level')),
                              DataColumn(label: Text('Status')),
                              DataColumn(label: Text('Actions')),
                            ],
                            rows: filtered.map((u) {
                              final isSuspended = !u.isActive;
                              final roleDisplay = _capitalize(u.role);
                              return DataRow(cells: [
                                DataCell(Text(
                                  u.fullName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                )),
                                DataCell(Text(u.email)),
                                DataCell(_RoleChip(role: roleDisplay)),
                                DataCell(
                                    Text(u.academicLevel ?? '—')),
                                DataCell(_StatusChip(
                                    status: isSuspended
                                        ? 'Suspended'
                                        : 'Active')),
                                DataCell(Row(
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        isSuspended
                                            ? Icons.check_circle_outline
                                            : Icons.block,
                                        size: 18,
                                        color: isSuspended
                                            ? AdminColors.success
                                            : AdminColors.warning,
                                      ),
                                      tooltip: isSuspended
                                          ? 'Activate'
                                          : 'Suspend',
                                      onPressed: () => _toggleSuspend(u),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                          Icons.manage_accounts_outlined,
                                          size: 18),
                                      tooltip: 'Change role',
                                      onPressed: () =>
                                          _showChangeRoleDialog(u),
                                    ),
                                  ],
                                )),
                              ]);
                            }).toList(),
                          ),
                        ),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleSuspend(AdminUser u) async {
    final endpoint = u.isActive
        ? '/admin/users/${u.id}/suspend'
        : '/admin/users/${u.id}/activate';
    final suspending = u.isActive;
    try {
      await adminApi.patch(endpoint);
      // Refresh the list so the new status shows immediately.
      ref.invalidate(adminUsersProvider);
      if (mounted) {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(suspending
                ? '${u.fullName} suspended.'
                : '${u.fullName} activated.'),
            backgroundColor:
                suspending ? AdminColors.warning : AdminColors.success,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Could not update user status. Please try again.')),
        );
      }
    }
  }

  Future<void> _changeRole(AdminUser u, String role) async {
    try {
      await adminApi.patch(
        '/admin/users/${u.id}/role',
        data: {'role': role.toLowerCase()},
      );
      // Refresh the list so the new role shows immediately.
      ref.invalidate(adminUsersProvider);
      if (mounted) {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${u.fullName} is now $role.'),
            backgroundColor: AdminColors.success,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Could not change role. Please try again.')),
        );
      }
    }
  }

  void _showChangeRoleDialog(AdminUser u) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Change Role — ${u.fullName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['Student', 'Moderator', 'Lecturer', 'Admin']
              .map((r) => ListTile(
                    title: Text(r),
                    onTap: () {
                      // Close only the dialog, then update in the
                      // background — the screen stays where it is.
                      Navigator.pop(ctx);
                      _changeRole(u, r);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1).toLowerCase()}';
}

class _RoleChip extends StatelessWidget {
  final String role;
  final bool isMobile;

  const _RoleChip({required this.role, this.isMobile = false});

  static const _colors = {
    'Admin': AdminColors.error,
    'Moderator': AdminColors.warning,
    'Lecturer': AdminColors.info,
    'Student': AdminColors.primary,
  };

  @override
  Widget build(BuildContext context) {
    final color = _colors[role] ?? AdminColors.primary;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 6 : 8,
        vertical: isMobile ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        role,
        style: TextStyle(
          color: color,
          fontSize: isMobile ? 10 : 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  final bool isMobile;

  const _StatusChip({required this.status, this.isMobile = false});

  @override
  Widget build(BuildContext context) {
    final isActive = status == 'Active';
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 6 : 8,
        vertical: isMobile ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: (isActive ? AdminColors.success : AdminColors.error)
            .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: isActive ? AdminColors.success : AdminColors.error,
          fontSize: isMobile ? 10 : 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isMobile;

  const _PageHeader({
    required this.title,
    required this.subtitle,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isMobile ? 20 : 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              color: AdminColors.grey600,
              fontSize: isMobile ? 12 : 14,
            ),
          ),
        ],
      );
}
