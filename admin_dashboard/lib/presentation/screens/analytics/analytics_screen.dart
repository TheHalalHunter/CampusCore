import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/admin_theme.dart';
import '../../../core/utils/api_client.dart';

// ─── Model ────────────────────────────────────────────────────────────────────

class AnalyticsData {
  final int totalUsers;
  final int newUsersToday;
  final int newUsersThisWeek;
  final int activeUsersToday;
  final int totalResources;
  final int pendingResources;
  final int approvedResources;
  final int totalQuestions;
  final int totalAnswers;
  final int totalStudyGroups;
  final List<Map<String, dynamic>> topDepartments;
  final List<Map<String, dynamic>> usersByLevel;
  final List<Map<String, dynamic>> resourcesPerDay;
  final List<Map<String, dynamic>> signupsPerDay;
  final List<Map<String, dynamic>> usersByRole;

  const AnalyticsData({
    required this.totalUsers,
    required this.newUsersToday,
    required this.newUsersThisWeek,
    required this.activeUsersToday,
    required this.totalResources,
    required this.pendingResources,
    required this.approvedResources,
    required this.totalQuestions,
    required this.totalAnswers,
    required this.totalStudyGroups,
    required this.topDepartments,
    required this.usersByLevel,
    required this.resourcesPerDay,
    required this.signupsPerDay,
    required this.usersByRole,
  });

  factory AnalyticsData.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> parseList(dynamic raw) {
      if (raw == null) return [];
      return (raw as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }

    return AnalyticsData(
      totalUsers: (json['totalUsers'] as num?)?.toInt() ?? 0,
      newUsersToday: (json['newUsersToday'] as num?)?.toInt() ?? 0,
      newUsersThisWeek: (json['newUsersThisWeek'] as num?)?.toInt() ?? 0,
      activeUsersToday: (json['activeUsersToday'] as num?)?.toInt() ?? 0,
      totalResources: (json['totalResources'] as num?)?.toInt() ?? 0,
      pendingResources: (json['pendingResources'] as num?)?.toInt() ?? 0,
      approvedResources: (json['approvedResources'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      totalAnswers: (json['totalAnswers'] as num?)?.toInt() ?? 0,
      totalStudyGroups: (json['totalStudyGroups'] as num?)?.toInt() ?? 0,
      topDepartments: parseList(json['topDepartments']),
      usersByLevel: parseList(json['usersByLevel']),
      resourcesPerDay: parseList(json['resourcesPerDay']),
      signupsPerDay: parseList(json['signupsPerDay']),
      usersByRole: parseList(json['usersByRole']),
    );
  }
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final analyticsProvider = FutureProvider<AnalyticsData>((ref) async {
  final response = await adminApi.get('/admin/analytics');
  final data = response.data['data'] ?? response.data;
  return AnalyticsData.fromJson(data as Map<String, dynamic>);
});

// ─── Screen ───────────────────────────────────────────────────────────────────

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(analyticsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Analytics',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AdminColors.grey900,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Platform usage and growth',
                    style: TextStyle(color: AdminColors.grey600),
                  ),
                ],
              ),
              analyticsAsync.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : IconButton(
                      icon: const Icon(Icons.refresh, color: AdminColors.grey600),
                      onPressed: () => ref.invalidate(analyticsProvider),
                      tooltip: 'Refresh',
                    ),
            ],
          ),
          const SizedBox(height: 28),
          analyticsAsync.when(
            data: (data) => _AnalyticsBody(data: data),
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.only(top: 80),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (err, _) => Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Column(
                  children: [
                    const Icon(Icons.error_outline,
                        color: AdminColors.error, size: 48),
                    const SizedBox(height: 12),
                    const Text(
                      'Failed to load analytics',
                      style: TextStyle(
                          color: AdminColors.grey900,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => ref.invalidate(analyticsProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Body ─────────────────────────────────────────────────────────────────────

class _AnalyticsBody extends StatelessWidget {
  final AnalyticsData data;
  const _AnalyticsBody({required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StatsCardsRow(data: data),
        const SizedBox(height: 28),
        _ChartsSection(data: data),
        const SizedBox(height: 28),
        _TopDepartmentsTable(departments: data.topDepartments),
        const SizedBox(height: 28),
      ],
    );
  }
}

// ─── Stats Cards ──────────────────────────────────────────────────────────────

class _StatsCardsRow extends StatelessWidget {
  final AnalyticsData data;
  const _StatsCardsRow({required this.data});

  @override
  Widget build(BuildContext context) {
    final cards = [
      _CardDef(
          label: 'Total Users',
          value: '${data.totalUsers}',
          icon: Icons.people_outlined,
          color: AdminColors.info),
      _CardDef(
          label: 'New This Week',
          value: '${data.newUsersThisWeek}',
          icon: Icons.person_add_outlined,
          color: AdminColors.success),
      _CardDef(
          label: 'Total Resources',
          value: '${data.totalResources}',
          icon: Icons.folder_outlined,
          color: AdminColors.primary),
      _CardDef(
          label: 'Pending Resources',
          value: '${data.pendingResources}',
          icon: Icons.pending_actions_outlined,
          color: AdminColors.warning),
      _CardDef(
          label: 'Total Questions',
          value: '${data.totalQuestions}',
          icon: Icons.help_outline,
          color: AdminColors.accent),
      _CardDef(
          label: 'Total Answers',
          value: '${data.totalAnswers}',
          icon: Icons.chat_bubble_outline,
          color: AdminColors.grey600),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossCount = constraints.maxWidth > 1100
            ? 6
            : constraints.maxWidth > 700
                ? 3
                : 2;
        return GridView.count(
          crossAxisCount: crossCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.6,
          children: cards.map((c) => _StatCard(def: c)).toList(),
        );
      },
    );
  }
}

class _CardDef {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _CardDef(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});
}

class _StatCard extends StatelessWidget {
  final _CardDef def;
  const _StatCard({required this.def});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: def.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(def.icon, color: def.color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    def.value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AdminColors.grey900,
                    ),
                  ),
                  Text(
                    def.label,
                    style: const TextStyle(
                        color: AdminColors.grey600, fontSize: 11),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Charts Section ───────────────────────────────────────────────────────────

class _ChartsSection extends StatelessWidget {
  final AnalyticsData data;
  const _ChartsSection({required this.data});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth > 900;
      if (wide) {
        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _SignupsLineChart(points: data.signupsPerDay)),
                const SizedBox(width: 16),
                Expanded(child: _ResourcesBarChart(points: data.resourcesPerDay)),
                const SizedBox(width: 16),
                Expanded(
                  child: _StudentDistributionCard(
                    levels: data.usersByLevel,
                    totalUsers: data.totalUsers,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _RoleDistributionCard(
                    usersByRole: data.usersByRole,
                    totalUsers: data.totalUsers,
                  ),
                ),
              ],
            ),
          ],
        );
      }
      return Column(
        children: [
          _SignupsLineChart(points: data.signupsPerDay),
          const SizedBox(height: 16),
          _ResourcesBarChart(points: data.resourcesPerDay),
          const SizedBox(height: 16),
          _StudentDistributionCard(
            levels: data.usersByLevel,
            totalUsers: data.totalUsers,
          ),
          const SizedBox(height: 16),
          _RoleDistributionCard(
            usersByRole: data.usersByRole,
            totalUsers: data.totalUsers,
          ),
        ],
      );
    });
  }
}

// ─── Signups Line Chart ───────────────────────────────────────────────────────

class _SignupsLineChart extends StatelessWidget {
  final List<Map<String, dynamic>> points;
  const _SignupsLineChart({required this.points});

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[];
    final labels = <String>[];

    for (int i = 0; i < points.length; i++) {
      final count = (points[i]['count'] as num?)?.toDouble() ?? 0;
      spots.add(FlSpot(i.toDouble(), count));
      final dateStr = points[i]['date']?.toString() ?? '';
      try {
        final d = DateTime.parse(dateStr);
        labels.add(DateFormat('MM/dd').format(d));
      } catch (_) {
        labels.add(dateStr);
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Signups per Day',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: AdminColors.grey900,
              ),
            ),
            const Text(
              'Last 7 days',
              style: TextStyle(fontSize: 11, color: AdminColors.grey600),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 180,
              child: spots.isEmpty
                  ? const Center(
                      child: Text('No data',
                          style: TextStyle(color: AdminColors.grey600)))
                  : LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => FlLine(
                            color: AdminColors.grey300.withValues(alpha: 0.5),
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              getTitlesWidget: (v, _) {
                                final idx = v.toInt();
                                if (idx < 0 || idx >= labels.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    labels[idx],
                                    style: const TextStyle(
                                        fontSize: 9,
                                        color: AdminColors.grey600),
                                  ),
                                );
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              getTitlesWidget: (v, _) => Text(
                                v.toInt().toString(),
                                style: const TextStyle(
                                    fontSize: 9, color: AdminColors.grey600),
                              ),
                            ),
                          ),
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: AdminColors.info,
                            barWidth: 2.5,
                            dotData: const FlDotData(show: true),
                            belowBarData: BarAreaData(
                              show: true,
                              color: AdminColors.info.withValues(alpha: 0.08),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Resources Bar Chart ──────────────────────────────────────────────────────

class _ResourcesBarChart extends StatelessWidget {
  final List<Map<String, dynamic>> points;
  const _ResourcesBarChart({required this.points});

  @override
  Widget build(BuildContext context) {
    final groups = <BarChartGroupData>[];
    final labels = <String>[];

    for (int i = 0; i < points.length; i++) {
      final count = (points[i]['count'] as num?)?.toDouble() ?? 0;
      groups.add(BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: count,
            color: AdminColors.primary,
            width: 20,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ));
      final dateStr = points[i]['date']?.toString() ?? '';
      try {
        final d = DateTime.parse(dateStr);
        labels.add(DateFormat('MM/dd').format(d));
      } catch (_) {
        labels.add(dateStr);
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resources Uploaded',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: AdminColors.grey900,
              ),
            ),
            const Text(
              'Last 7 days',
              style: TextStyle(fontSize: 11, color: AdminColors.grey600),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 180,
              child: groups.isEmpty
                  ? const Center(
                      child: Text('No data',
                          style: TextStyle(color: AdminColors.grey600)))
                  : BarChart(
                      BarChartData(
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              getTitlesWidget: (v, _) {
                                final idx = v.toInt();
                                if (idx < 0 || idx >= labels.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    labels[idx],
                                    style: const TextStyle(
                                        fontSize: 9,
                                        color: AdminColors.grey600),
                                  ),
                                );
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              getTitlesWidget: (v, _) => Text(
                                v.toInt().toString(),
                                style: const TextStyle(
                                    fontSize: 9, color: AdminColors.grey600),
                              ),
                            ),
                          ),
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                        ),
                        barGroups: groups,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Student Distribution Card (Animated Progress Bars) ──────────────────────

class _StudentDistributionCard extends StatefulWidget {
  final List<Map<String, dynamic>> levels;
  final int totalUsers;
  const _StudentDistributionCard(
      {required this.levels, required this.totalUsers});

  @override
  State<_StudentDistributionCard> createState() =>
      _StudentDistributionCardState();
}

class _StudentDistributionCardState extends State<_StudentDistributionCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  static const _levelColors = [
    Color(0xFF4F46E5), // 100L – indigo
    Color(0xFF0EA5E9), // 200L – sky blue
    Color(0xFF10B981), // 300L – emerald
    Color(0xFFF59E0B), // 400L – amber
    Color(0xFFEF4444), // 500L – red
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.levels.fold<int>(
        0, (sum, e) => sum + ((e['count'] as num?)?.toInt() ?? 0));

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Students by Academic Level',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: AdminColors.grey900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Total: ${widget.totalUsers} students',
            style: const TextStyle(fontSize: 11, color: AdminColors.grey600),
          ),
          const SizedBox(height: 20),
          if (widget.levels.isEmpty)
            const Center(
              child: Text('No data',
                  style: TextStyle(color: AdminColors.grey600)),
            )
          else
            AnimatedBuilder(
              animation: _animation,
              builder: (context, _) {
                return Column(
                  children: [
                    for (int i = 0; i < widget.levels.length; i++) ...[
                      _LevelBar(
                        label:
                            widget.levels[i]['level']?.toString() ?? '—',
                        count:
                            (widget.levels[i]['count'] as num?)?.toInt() ?? 0,
                        total: total,
                        color: _levelColors[i % _levelColors.length],
                        animationValue: _animation.value,
                      ),
                      if (i < widget.levels.length - 1)
                        const SizedBox(height: 10),
                    ],
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _LevelBar extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;
  final double animationValue;

  const _LevelBar({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
    required this.animationValue,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? count / total : 0.0;
    final pctDisplay = (pct * 100).toStringAsFixed(1);

    return Row(
      children: [
        SizedBox(
          width: 36,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: AdminColors.grey900,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: AdminColors.grey300.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  Container(
                    height: 10,
                    width: constraints.maxWidth * animationValue * pct,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count students',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 38,
          child: Text(
            '$pctDisplay%',
            style: const TextStyle(fontSize: 11, color: AdminColors.grey600),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}

// ─── Role Distribution Card (Donut Chart) ─────────────────────────────────────

class _RoleDistributionCard extends StatefulWidget {
  final List<Map<String, dynamic>> usersByRole;
  final int totalUsers;
  const _RoleDistributionCard(
      {required this.usersByRole, required this.totalUsers});

  @override
  State<_RoleDistributionCard> createState() => _RoleDistributionCardState();
}

class _RoleDistributionCardState extends State<_RoleDistributionCard> {
  int _touchedIndex = -1;

  static const _roleColors = {
    'student': Color(0xFF4F46E5),
    'lecturer': Color(0xFF10B981),
    'moderator': Color(0xFF0EA5E9),
    'admin': Color(0xFFEF4444),
  };

  static const _defaultColor = Color(0xFF94A3B8);

  Color _colorForRole(String role) =>
      _roleColors[role.toLowerCase()] ?? _defaultColor;

  @override
  Widget build(BuildContext context) {
    final sections = <PieChartSectionData>[];
    for (int i = 0; i < widget.usersByRole.length; i++) {
      final count =
          (widget.usersByRole[i]['count'] as num?)?.toDouble() ?? 0;
      final role = widget.usersByRole[i]['role']?.toString() ?? '';
      final color = _colorForRole(role);
      final isTouched = i == _touchedIndex;
      sections.add(PieChartSectionData(
        value: count,
        color: color,
        title: '',
        radius: isTouched ? 68 : 56,
      ));
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'User Role Distribution',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: AdminColors.grey900,
            ),
          ),
          const Text(
            'By assigned role',
            style: TextStyle(fontSize: 11, color: AdminColors.grey600),
          ),
          const SizedBox(height: 20),
          if (widget.usersByRole.isEmpty)
            const Center(
              child: Text('No data',
                  style: TextStyle(color: AdminColors.grey600)),
            )
          else
            Column(
              children: [
                SizedBox(
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sections: sections,
                          centerSpaceRadius: 55,
                          sectionsSpace: 2,
                          pieTouchData: PieTouchData(
                            touchCallback:
                                (FlTouchEvent event, pieTouchResponse) {
                              setState(() {
                                if (!event.isInterestedForInteractions ||
                                    pieTouchResponse == null ||
                                    pieTouchResponse.touchedSection == null) {
                                  _touchedIndex = -1;
                                  return;
                                }
                                _touchedIndex = pieTouchResponse
                                    .touchedSection!.touchedSectionIndex;
                              });
                            },
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${widget.totalUsers}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AdminColors.grey900,
                            ),
                          ),
                          const Text(
                            'Total',
                            style: TextStyle(
                                fontSize: 11, color: AdminColors.grey600),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final entry in widget.usersByRole)
                      _RoleLegendChip(
                        role: entry['role']?.toString() ?? '',
                        count: (entry['count'] as num?)?.toInt() ?? 0,
                        color: _colorForRole(
                            entry['role']?.toString() ?? ''),
                      ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _RoleLegendChip extends StatelessWidget {
  final String role;
  final int count;
  final Color color;
  const _RoleLegendChip(
      {required this.role, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            role,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color),
          ),
          const SizedBox(width: 4),
          Text(
            '($count)',
            style: const TextStyle(fontSize: 11, color: AdminColors.grey600),
          ),
        ],
      ),
    );
  }
}

// ─── Top Departments Table ────────────────────────────────────────────────────

class _TopDepartmentsTable extends StatelessWidget {
  final List<Map<String, dynamic>> departments;
  const _TopDepartmentsTable({required this.departments});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top Departments by Users',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: AdminColors.grey900,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: departments.isEmpty ? 80 : (departments.length * 52.0 + 56).clamp(100, 400),
              child: departments.isEmpty
                  ? const Center(
                      child: Text('No department data',
                          style: TextStyle(color: AdminColors.grey600)))
                  : DataTable2(
                      columnSpacing: 16,
                      horizontalMargin: 0,
                      headingRowColor: WidgetStateProperty.all(
                          AdminColors.background),
                      headingTextStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AdminColors.grey900,
                      ),
                      dataTextStyle: const TextStyle(
                        fontSize: 13,
                        color: AdminColors.grey900,
                      ),
                      columns: const [
                        DataColumn2(
                          label: Text('#'),
                          size: ColumnSize.S,
                        ),
                        DataColumn2(
                          label: Text('Department'),
                          size: ColumnSize.L,
                        ),
                        DataColumn2(
                          label: Text('Users'),
                          size: ColumnSize.S,
                          numeric: true,
                        ),
                      ],
                      rows: [
                        for (int i = 0; i < departments.length; i++)
                          DataRow2(
                            cells: [
                              DataCell(Text('${i + 1}')),
                              DataCell(Text(
                                departments[i]['name']?.toString() ?? '—',
                                overflow: TextOverflow.ellipsis,
                              )),
                              DataCell(Text(
                                '${(departments[i]['userCount'] as num?)?.toInt() ?? 0}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AdminColors.primary),
                              )),
                            ],
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
