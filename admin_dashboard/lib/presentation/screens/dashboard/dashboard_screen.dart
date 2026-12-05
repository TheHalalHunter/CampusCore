import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/admin_theme.dart';
import '../../../core/utils/api_client.dart';

// ─── Role colour constants ────────────────────────────────────────────────────

const _roleColors = <String, Color>{
  'student':   Color(0xFF4F46E5),
  'moderator': Color(0xFFF59E0B),
  'lecturer':  Color(0xFF10B981),
  'admin':     Color(0xFFEF4444),
};

// ─── Providers ────────────────────────────────────────────────────────────────

final statsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  try {
    final response = await adminApi.get('/admin/stats');
    final data = response.data['data'] ?? response.data;
    return data as Map<String, dynamic>;
  } catch (_) {
    return {'totalUsers': 0, 'activeUsers': 0, 'byRole': []};
  }
});

final pendingCountProvider = FutureProvider<int>((ref) async {
  try {
    final response = await adminApi.get('/resources/moderation/pending');
    final data = response.data['data'] ?? response.data;
    return (data as List).length;
  } catch (_) {
    return 0;
  }
});

final departmentCountProvider = FutureProvider<int>((ref) async {
  try {
    final response = await adminApi.get('/departments');
    final data = response.data['data'] ?? response.data;
    return (data as List).length;
  } catch (_) {
    return 0;
  }
});

// ─── Screen ───────────────────────────────────────────────────────────────────

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(statsProvider);
    final pendingAsync = ref.watch(pendingCountProvider);
    final deptsAsync = ref.watch(departmentCountProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _PageHeader(
              title: 'Dashboard', subtitle: 'Platform overview'),
          const SizedBox(height: 28),

          // Stat cards
          statsAsync.when(
            data: (stats) {
              final total =
                  (stats['totalUsers'] as num?)?.toInt() ?? 0;
              final active =
                  (stats['activeUsers'] as num?)?.toInt() ?? 0;
              final pending =
                  pendingAsync.valueOrNull ?? 0;
              final depts = deptsAsync.valueOrNull ?? 0;

              return LayoutBuilder(builder: (context, constraints) {
                final crossCount =
                    constraints.maxWidth > 900 ? 4 : 2;
                return GridView.count(
                  crossAxisCount: crossCount,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.7,
                  children: [
                    _StatCard(
                        label: 'Total Users',
                        value: '$total',
                        icon: Icons.people,
                        color: AdminColors.info),
                    _StatCard(
                        label: 'Active Users',
                        value: '$active',
                        icon: Icons.person_outline,
                        color: AdminColors.success),
                    _StatCard(
                        label: 'Pending Review',
                        value: '$pending',
                        icon: Icons.pending_actions,
                        color: AdminColors.warning),
                    _StatCard(
                        label: 'Departments',
                        value: '$depts',
                        icon: Icons.school,
                        color: AdminColors.primary),
                  ],
                );
              });
            },
            loading: () =>
                const Center(child: CircularProgressIndicator()),
            error: (_, __) =>
                const Text('Could not load stats'),
          ),
          const SizedBox(height: 28),

          // Users by role — animated horizontal progress bars
          statsAsync.when(
            data: (stats) {
              final byRole = (stats['byRole'] as List? ?? [])
                  .where((r) =>
                      (r as Map)['role']?.toString().toLowerCase() != 'admin')
                  .toList();
              return _UsersByRoleCard(byRole: byRole);
            },
            loading: () => const SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator())),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 28),

          // Recent activity — real pending resources
          _RecentActivity(),
        ],
      ),
    );
  }
}

// ─── Recent Activity (live) ───────────────────────────────────────────────────

class _RecentActivity extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingCountProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Quick Stats',
                style: TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 16),
            ListTile(
              dense: true,
              leading: const Icon(Icons.pending_actions,
                  color: AdminColors.warning, size: 20),
              title: Text(
                pendingAsync.valueOrNull == 0
                    ? 'No resources pending review'
                    : '${pendingAsync.valueOrNull} resource(s) awaiting review',
                style: const TextStyle(
                    color: AdminColors.grey900,
                    fontWeight: FontWeight.w500),
              ),
              trailing: const Icon(Icons.arrow_forward_ios,
                  size: 12, color: AdminColors.grey600),
            ),
            const ListTile(
              dense: true,
              leading: Icon(Icons.check_circle_outline,
                  color: AdminColors.success, size: 20),
              title: Text('Platform is running normally',
                  style: TextStyle(
                      color: AdminColors.grey900,
                      fontWeight: FontWeight.w500)),
              trailing: Icon(Icons.arrow_forward_ios,
                  size: 12, color: AdminColors.grey600),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Widgets ─────────────────────────────────────────────────────────────────

class _PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const _PageHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AdminColors.grey900)),
        const SizedBox(height: 4),
        Text(subtitle,
            style: const TextStyle(color: AdminColors.grey600)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(value,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AdminColors.grey900)),
                Text(label,
                    style: const TextStyle(
                        color: AdminColors.grey600, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Users by Role Card ───────────────────────────────────────────────────────

class _UsersByRoleCard extends StatefulWidget {
  final List byRole;
  const _UsersByRoleCard({required this.byRole});

  @override
  State<_UsersByRoleCard> createState() => _UsersByRoleCardState();
}

class _UsersByRoleCardState extends State<_UsersByRoleCard> {
  @override
  Widget build(BuildContext context) {
    final total = widget.byRole.fold<int>(0, (sum, r) {
      final count = int.tryParse((r as Map)['count'].toString()) ?? 0;
      return sum + count;
    });

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Users by Role',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AdminColors.grey900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Total Users: $total',
            style: const TextStyle(
              fontSize: 12,
              color: AdminColors.grey600,
            ),
          ),
          const SizedBox(height: 20),
          if (widget.byRole.isEmpty)
            const Center(
              child: Text('No data',
                  style: TextStyle(color: AdminColors.grey600)),
            )
          else
            ...widget.byRole.map((r) {
              final map = r as Map;
              final role = map['role']?.toString() ?? '';
              final count =
                  int.tryParse(map['count'].toString()) ?? 0;
              final color =
                  _roleColors[role] ?? const Color(0xFF6B7280);
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _RoleProgressRow(
                  role: role,
                  count: count,
                  total: total,
                  color: color,
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ─── Role Progress Row ────────────────────────────────────────────────────────

class _RoleProgressRow extends StatefulWidget {
  final String role;
  final int count;
  final int total;
  final Color color;

  const _RoleProgressRow({
    required this.role,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  State<_RoleProgressRow> createState() => _RoleProgressRowState();
}

class _RoleProgressRowState extends State<_RoleProgressRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  IconData _iconForRole(String role) {
    switch (role) {
      case 'student':
        return Icons.school;
      case 'moderator':
        return Icons.verified_user;
      case 'lecturer':
        return Icons.cast_for_education;
      case 'admin':
        return Icons.admin_panel_settings;
      default:
        return Icons.person;
    }
  }

  String _titleCase(String s) {
    if (s.isEmpty) return s;
    return '${s[0].toUpperCase()}${s.substring(1)}';
  }

  @override
  Widget build(BuildContext context) {
    final fraction =
        widget.total > 0 ? widget.count / widget.total : 0.0;
    final pct = (fraction * 100).toStringAsFixed(1);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Role icon circle
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _iconForRole(widget.role),
            color: widget.color,
            size: 18,
          ),
        ),
        const SizedBox(width: 12),

        // Role name + progress bar
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _titleCase(widget.role),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: AdminColors.grey900,
                ),
              ),
              const SizedBox(height: 6),
              LayoutBuilder(
                builder: (context, constraints) {
                  return AnimatedBuilder(
                    animation: _animation,
                    builder: (context, _) {
                      return Stack(
                        children: [
                          // Background bar
                          Container(
                            height: 8,
                            width: constraints.maxWidth,
                            decoration: BoxDecoration(
                              color: AdminColors.grey300,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          // Filled portion
                          Container(
                            height: 8,
                            width: _animation.value *
                                fraction *
                                constraints.maxWidth,
                            decoration: BoxDecoration(
                              color: widget.color,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),

        // Count badge + percentage
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${widget.count}',
                style: TextStyle(
                  color: widget.color,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$pct%',
              style: const TextStyle(
                color: AdminColors.grey600,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
