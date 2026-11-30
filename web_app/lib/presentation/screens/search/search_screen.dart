import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../providers/search_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    ref.read(searchProvider.notifier).search(value);
  }

  @override
  Widget build(BuildContext context) {
    final search = ref.watch(searchProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navyDark,
        titleSpacing: 8,
        title: TextField(
          controller: _ctrl,
          focusNode: _focusNode,
          onChanged: _onChanged,
          style: const TextStyle(
            color: Colors.white,
            fontFamily: 'Nunito',
            fontSize: 15,
          ),
          decoration: InputDecoration(
            hintText: 'Search courses, resources, questions…',
            hintStyle: const TextStyle(
              color: AppColors.textOnDarkSub,
              fontFamily: 'Nunito',
              fontSize: 15,
            ),
            filled: true,
            fillColor: AppColors.navyMid,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.cyanBright, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            prefixIcon: const Icon(Icons.search, color: AppColors.textOnDarkSub, size: 20),
            suffixIcon: _ctrl.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear,
                        size: 18, color: AppColors.textOnDarkSub),
                    onPressed: () {
                      _ctrl.clear();
                      ref.read(searchProvider.notifier).clear();
                    },
                  )
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(searchProvider.notifier).clear();
              context.go('/');
            },
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.cyanBright, fontFamily: 'Nunito'),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(search),
    );
  }

  Widget _buildBody(SearchState search) {
    if (!search.hasQuery) {
      return const _EmptyState(
        icon: Icons.search,
        title: 'Search CampusCore',
        subtitle: 'Find courses, resources and community questions.',
      );
    }

    if (search.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (search.error != null) {
      return _EmptyState(
        icon: Icons.error_outline,
        title: 'Search failed',
        subtitle: search.error!,
      );
    }

    if (!search.hasResults) {
      return _EmptyState(
        icon: Icons.search_off,
        title: 'No results found for "${search.query}"',
        subtitle: 'Try different keywords.',
      );
    }

    final results = search.results!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Courses section
        if (results.courses.isNotEmpty) ...[
          _SectionHeader(label: 'Courses', count: results.courses.length),
          ...results.courses.map((c) => _CourseResultTile(course: c)),
          const SizedBox(height: 8),
        ],

        // Resources section
        if (results.resources.isNotEmpty) ...[
          _SectionHeader(label: 'Resources', count: results.resources.length),
          ...results.resources.map((r) => _ResourceResultTile(resource: r)),
          const SizedBox(height: 8),
        ],

        // Questions section
        if (results.questions.isNotEmpty) ...[
          _SectionHeader(label: 'Questions', count: results.questions.length),
          ...results.questions.map((q) => _QuestionResultTile(question: q)),
        ],
      ],
    );
  }
}

// ─── Section header ───────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  final int count;
  const _SectionHeader({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: AppColors.textSecondary,
              fontFamily: 'Nunito',
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                fontFamily: 'Nunito',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Course result tile ───────────────────────────────────────────────────────

class _CourseResultTile extends StatelessWidget {
  final Map<String, dynamic> course;
  const _CourseResultTile({required this.course});

  @override
  Widget build(BuildContext context) {
    final id = course['id'] as String? ?? '';
    final title = course['title'] as String? ?? '';
    final courseCode = course['courseCode'] as String? ?? '';
    final level = course['academicLevel'] ?? '';
    final semester = course['semester'] ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.menu_book_outlined,
              color: AppColors.primary, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            fontFamily: 'Nunito',
          ),
        ),
        subtitle: Text(
          '$courseCode • $level • Sem $semester',
          style: const TextStyle(fontSize: 12, fontFamily: 'Nunito'),
        ),
        onTap: () => context.go('/courses/$id'),
      ),
    );
  }
}

// ─── Resource result tile ─────────────────────────────────────────────────────

class _ResourceResultTile extends StatelessWidget {
  final Map<String, dynamic> resource;
  const _ResourceResultTile({required this.resource});

  @override
  Widget build(BuildContext context) {
    final title = resource['title'] as String? ?? '';
    final type = resource['type'] as String? ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.description_outlined,
              color: AppColors.accent, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            fontFamily: 'Nunito',
          ),
        ),
        subtitle: Text(
          type,
          style: const TextStyle(fontSize: 12, fontFamily: 'Nunito'),
        ),
        trailing: const Icon(Icons.arrow_forward_ios,
            size: 14, color: AppColors.textHint),
        onTap: () => context.go('/resources'),
      ),
    );
  }
}

// ─── Question result tile ─────────────────────────────────────────────────────

class _QuestionResultTile extends StatelessWidget {
  final Map<String, dynamic> question;
  const _QuestionResultTile({required this.question});

  @override
  Widget build(BuildContext context) {
    final id = question['id'] as String? ?? '';
    final title = question['title'] as String? ?? '';
    final answerCount = question['answerCount'] ?? question['_count']?['answers'] ?? 0;
    final isResolved = question['isResolved'] as bool? ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.help_outline,
              color: AppColors.info, size: 20),
        ),
        title: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            fontFamily: 'Nunito',
          ),
        ),
        subtitle: Text(
          '$answerCount answers',
          style: const TextStyle(fontSize: 12, fontFamily: 'Nunito'),
        ),
        trailing: isResolved
            ? const Icon(Icons.check_circle, size: 16, color: AppColors.success)
            : null,
        onTap: () => context.go('/community/$id'),
      ),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _EmptyState(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.grey400),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: AppColors.textPrimary,
                fontFamily: 'Nunito',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontFamily: 'Nunito',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
