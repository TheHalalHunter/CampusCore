import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/utils/supabase_storage.dart';
import '../../../app/theme/admin_theme.dart';
import '../../../core/providers/admin_departments_provider.dart';
import '../../../core/utils/api_client.dart';

// ─── Models ───────────────────────────────────────────────────────────────────

class PendingResource {
  final String id;
  final String title;
  final String? description;
  final String fileUrl;
  final String? fileType;
  final String type;
  final String uploaderId;
  final String? academicYear;
  final String? courseId;
  final String? departmentId;

  const PendingResource({
    required this.id,
    required this.title,
    this.description,
    required this.fileUrl,
    this.fileType,
    required this.type,
    required this.uploaderId,
    this.academicYear,
    this.courseId,
    this.departmentId,
  });

  factory PendingResource.fromJson(Map<String, dynamic> json) =>
      PendingResource(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        fileUrl: json['fileUrl'] as String? ?? json['file_url'] as String? ?? '',
        fileType: json['fileType'] as String? ?? json['file_type'] as String?,
        type: json['type'] as String? ?? 'other',
        uploaderId:
            json['uploaderId'] as String? ?? json['uploader_id'] as String? ?? '',
        academicYear:
            json['academicYear'] as String? ?? json['academic_year'] as String?,
        courseId:
            json['courseId'] as String? ?? json['course_id'] as String?,
        departmentId:
            json['departmentId'] as String? ?? json['department_id'] as String?,
      );

  String get typeLabel {
    switch (type) {
      case 'lecture_note':
        return 'Lecture Note';
      case 'past_question':
        return 'Past Question';
      case 'slide':
        return 'Slide';
      case 'practical_manual':
        return 'Practical Manual';
      case 'assignment':
        return 'Assignment';
      default:
        return 'Resource';
    }
  }
}

class AllResource {
  final String id;
  final String title;
  final String? description;
  final String fileUrl;
  final String? fileType;
  final String type;
  final String uploaderId;
  final String? academicYear;
  final String? courseId;
  final String? departmentId;
  final String status;
  final String? stellarTxHash;

  const AllResource({
    required this.id,
    required this.title,
    this.description,
    required this.fileUrl,
    this.fileType,
    required this.type,
    required this.uploaderId,
    this.academicYear,
    this.courseId,
    this.departmentId,
    required this.status,
    this.stellarTxHash,
  });

  factory AllResource.fromJson(Map<String, dynamic> json) => AllResource(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        description: json['description'] as String?,
        fileUrl:
            json['fileUrl'] as String? ?? json['file_url'] as String? ?? '',
        fileType:
            json['fileType'] as String? ?? json['file_type'] as String?,
        type: json['type'] as String? ?? 'other',
        uploaderId: json['uploaderId'] as String? ??
            json['uploader_id'] as String? ??
            '',
        academicYear:
            json['academicYear'] as String? ?? json['academic_year'] as String?,
        courseId:
            json['courseId'] as String? ?? json['course_id'] as String?,
        departmentId:
            json['departmentId'] as String? ?? json['department_id'] as String?,
        status: json['status'] as String? ?? 'pending',
        stellarTxHash:
            json['stellarTxHash'] as String? ?? json['stellar_tx_hash'] as String?,
      );

  String get typeLabel {
    switch (type) {
      case 'lecture_note':
        return 'Lecture Note';
      case 'past_question':
        return 'Past Question';
      case 'slide':
        return 'Slide';
      case 'practical_manual':
        return 'Practical Manual';
      case 'assignment':
        return 'Assignment';
      default:
        return 'Resource';
    }
  }
}

// ─── Providers ────────────────────────────────────────────────────────────────

final pendingResourcesProvider =
    FutureProvider<List<PendingResource>>((ref) async {
  final response = await adminApi.get('/resources/moderation/pending');
  final data = (response.data['data'] ?? response.data) as List;
  return data
      .map((r) => PendingResource.fromJson(r as Map<String, dynamic>))
      .toList();
});

final allResourcesProvider =
    FutureProvider<List<AllResource>>((ref) async {
  final response = await adminApi.get('/resources/admin/all');
  final data = (response.data['data'] ?? response.data) as List;
  return data
      .map((r) => AllResource.fromJson(r as Map<String, dynamic>))
      .toList();
});

/// FutureProvider.family for courses by departmentId (used inside the upload dialog).
final adminResourceCoursesProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
        (ref, departmentId) async {
  try {
    final response =
        await adminApi.get('/courses', params: {'departmentId': departmentId});
    final data = (response.data['data'] ?? response.data) as List;
    return data.cast<Map<String, dynamic>>();
  } catch (_) {
    return [];
  }
});

// ─── Screen ───────────────────────────────────────────────────────────────────

class ModerationScreen extends ConsumerWidget {
  const ModerationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingResourcesProvider);
    final allAsync = ref.watch(allResourcesProvider);

    return DefaultTabController(
      length: 2,
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row: title/subtitle on the left, Upload button on the right
            Row(
              children: [
                const Expanded(
                  child: _PageHeader(
                    title: 'Resource Moderation',
                    subtitle: 'Review and approve student submissions',
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    await showDialog<void>(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => UncontrolledProviderScope(
                        container: ProviderScope.containerOf(context),
                        child: const _UploadResourceDialog(),
                      ),
                    );
                    ref.invalidate(pendingResourcesProvider);
                    ref.invalidate(allResourcesProvider);
                  },
                  icon: const Icon(Icons.upload_file, size: 18),
                  label: const Text('Upload Resource'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Stats row
            pendingAsync.when(
              data: (resources) => Row(children: [
                _MiniStat(
                    label: 'Pending',
                    value: '${resources.length}',
                    color: AdminColors.warning),
                const SizedBox(width: 12),
                allAsync.when(
                  data: (all) => _MiniStat(
                      label: 'Total',
                      value: '${all.length}',
                      color: AdminColors.primary),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ]),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 16),

            const TabBar(
              tabs: [
                Tab(text: 'Pending Review'),
                Tab(text: 'All Resources'),
              ],
              labelColor: AdminColors.primary,
              unselectedLabelColor: AdminColors.grey600,
              indicatorColor: AdminColors.primary,
              labelStyle: TextStyle(
                  fontFamily: 'Nunito', fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: TabBarView(
                children: [
                  // Tab 0: Pending Review
                  _PendingTab(pendingAsync: pendingAsync),
                  // Tab 1: All Resources
                  _AllResourcesTab(allAsync: allAsync),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Pending Tab ──────────────────────────────────────────────────────────────

class _PendingTab extends ConsumerWidget {
  final AsyncValue<List<PendingResource>> pendingAsync;
  const _PendingTab({required this.pendingAsync});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return pendingAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AdminColors.error),
            const SizedBox(height: 12),
            const Text(
              'Could not load pending submissions. Check your connection and try again.',
              style: TextStyle(
                color: AdminColors.error,
                fontFamily: 'Nunito',
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () => ref.invalidate(pendingResourcesProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry',
                  style: TextStyle(fontFamily: 'Nunito')),
            ),
          ],
        ),
      ),
      data: (resources) {
        if (resources.isEmpty) {
          return const Center(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_outline,
                      size: 56, color: AdminColors.success),
                  SizedBox(height: 16),
                  Text('All caught up!',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 16)),
                  SizedBox(height: 8),
                  Text('No resources pending review.',
                      style: TextStyle(color: AdminColors.grey600)),
                ]),
          );
        }
        return ListView.builder(
          itemCount: resources.length,
          itemBuilder: (_, i) => _PendingCard(
            resource: resources[i],
            onReview: (approved, note) async {
              try {
                await adminApi.patch(
                  '/resources/${resources[i].id}/review',
                  data: {
                    'status': approved ? 'approved' : 'rejected',
                    if (note != null && note.isNotEmpty) 'reviewNote': note,
                  },
                );
                ref.invalidate(pendingResourcesProvider);
                ref.invalidate(allResourcesProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(approved
                        ? '✅ Resource approved!'
                        : '❌ Resource rejected.'),
                    backgroundColor:
                        approved ? AdminColors.success : AdminColors.error,
                  ));
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text(
                        'Could not submit review. Please try again.'),
                    backgroundColor: AdminColors.error,
                  ));
                }
              }
            },
            onEdit: () {
              showDialog<void>(
                context: context,
                builder: (_) => UncontrolledProviderScope(
                  container: ProviderScope.containerOf(context),
                  child: _EditResourceDialog(
                    resourceId: resources[i].id,
                    initialTitle: resources[i].title,
                    initialType: resources[i].type,
                    initialDepartmentId: resources[i].departmentId,
                    initialCourseId: resources[i].courseId,
                    initialAcademicYear: resources[i].academicYear,
                    onSaved: () {
                      ref.invalidate(pendingResourcesProvider);
                      ref.invalidate(allResourcesProvider);
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ─── All Resources Tab ────────────────────────────────────────────────────────

class _AllResourcesTab extends ConsumerWidget {
  final AsyncValue<List<AllResource>> allAsync;
  const _AllResourcesTab({required this.allAsync});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return allAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AdminColors.error),
            const SizedBox(height: 12),
            const Text(
              'Could not load resources. Check your connection and try again.',
              style: TextStyle(
                  color: AdminColors.error, fontFamily: 'Nunito', fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () => ref.invalidate(allResourcesProvider),
              icon: const Icon(Icons.refresh),
              label:
                  const Text('Retry', style: TextStyle(fontFamily: 'Nunito')),
            ),
          ],
        ),
      ),
      data: (resources) {
        if (resources.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.folder_open_outlined,
                    size: 56, color: AdminColors.grey600),
                SizedBox(height: 16),
                Text('No resources yet.',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16)),
              ],
            ),
          );
        }
        return ListView.builder(
          itemCount: resources.length,
          itemBuilder: (_, i) => _AllResourceCard(
            resource: resources[i],
            onStellarVerified: () { ref.invalidate(allResourcesProvider); },
            onEdit: () {
              showDialog<void>(
                context: context,
                builder: (_) => UncontrolledProviderScope(
                  container: ProviderScope.containerOf(context),
                  child: _EditResourceDialog(
                    resourceId: resources[i].id,
                    initialTitle: resources[i].title,
                    initialType: resources[i].type,
                    initialDepartmentId: resources[i].departmentId,
                    initialCourseId: resources[i].courseId,
                    initialAcademicYear: resources[i].academicYear,
                    onSaved: () {
                      ref.invalidate(allResourcesProvider);
                      ref.invalidate(pendingResourcesProvider);
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ─── Edit Resource Dialog ─────────────────────────────────────────────────────

class _EditResourceDialog extends ConsumerStatefulWidget {
  final String resourceId;
  final String initialTitle;
  final String initialType;
  final String? initialDepartmentId;
  final String? initialCourseId;
  final String? initialAcademicYear;
  final VoidCallback onSaved;

  const _EditResourceDialog({
    required this.resourceId,
    required this.initialTitle,
    required this.initialType,
    this.initialDepartmentId,
    this.initialCourseId,
    this.initialAcademicYear,
    required this.onSaved,
  });

  @override
  ConsumerState<_EditResourceDialog> createState() =>
      _EditResourceDialogState();
}

class _EditResourceDialogState extends ConsumerState<_EditResourceDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _yearCtrl;

  String? _selectedType;
  String? _selectedDeptId;
  String? _selectedCourseId;
  bool _saving = false;

  static const _typeOptions = <String, String>{
    'lecture_note': 'Lecture Note',
    'past_question': 'Past Question',
    'slide': 'Slide',
    'practical_manual': 'Practical Manual',
    'assignment': 'Assignment',
    'other': 'Other',
  };

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.initialTitle);
    _yearCtrl = TextEditingController(text: widget.initialAcademicYear ?? '');
    _selectedType = widget.initialType;
    _selectedDeptId = widget.initialDepartmentId;
    _selectedCourseId = widget.initialCourseId;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _yearCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await adminApi.patch('/resources/${widget.resourceId}', data: {
        'title': _titleCtrl.text.trim(),
        'type': _selectedType,
        if (_selectedCourseId != null) 'courseId': _selectedCourseId,
        if (_yearCtrl.text.trim().isNotEmpty)
          'academicYear': _yearCtrl.text.trim(),
      });
      widget.onSaved();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('✅ Resource updated!',
              style: TextStyle(fontFamily: 'Nunito')),
          backgroundColor: AdminColors.success,
        ));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Could not update resource. Please try again.',
              style: TextStyle(fontFamily: 'Nunito')),
          backgroundColor: AdminColors.error,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final deptsAsync = ref.watch(adminDepartmentsSharedProvider);

    return AlertDialog(
      title: const Text('Edit Resource',
          style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700)),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),

                // Resource Type
                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  decoration:
                      const InputDecoration(labelText: 'Resource Type'),
                  items: _typeOptions.entries
                      .map((e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedType = v),
                  validator: (v) => v == null ? 'Required' : null,
                ),
                const SizedBox(height: 12),

                // Department
                deptsAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) =>
                      const Text('Could not load departments.'),
                  data: (depts) => DropdownButtonFormField<String>(
                    key: ValueKey(_selectedDeptId),
                    initialValue: _selectedDeptId,
                    decoration:
                        const InputDecoration(labelText: 'Department'),
                    items: depts
                        .map((d) => DropdownMenuItem(
                              value: d.id,
                              child: Text(d.name),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() {
                      _selectedDeptId = v;
                      _selectedCourseId = null;
                    }),
                  ),
                ),
                const SizedBox(height: 12),

                // Course (only shown when a department is selected)
                if (_selectedDeptId != null) ...[
                  ref
                      .watch(adminResourceCoursesProvider(_selectedDeptId!))
                      .when(
                        loading: () => const LinearProgressIndicator(),
                        error: (_, __) =>
                            const Text('Could not load courses.'),
                        data: (courses) =>
                            DropdownButtonFormField<String>(
                          key: ValueKey(_selectedCourseId),
                          initialValue: _selectedCourseId,
                          decoration:
                              const InputDecoration(labelText: 'Course'),
                          items: courses
                              .map((c) => DropdownMenuItem(
                                    value: c['id'] as String,
                                    child: Text(
                                        '${c['courseCode'] ?? c['course_code'] ?? ''} – ${c['title'] ?? ''}'),
                                  ))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedCourseId = v),
                        ),
                      ),
                  const SizedBox(height: 12),
                ],

                // Academic Year (optional)
                TextFormField(
                  controller: _yearCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Academic Year (optional)',
                    hintText: '2024/2025',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
              foregroundColor: Colors.white),
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}

// ─── Upload Resource Dialog ───────────────────────────────────────────────────

class _UploadResourceDialog extends ConsumerStatefulWidget {
  const _UploadResourceDialog();

  @override
  ConsumerState<_UploadResourceDialog> createState() =>
      _UploadResourceDialogState();
}

class _UploadResourceDialogState
    extends ConsumerState<_UploadResourceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();

  String? _selectedType;
  String? _selectedDeptId;
  String? _selectedCourseId;
  PlatformFile? _pickedFile;
  double? _uploadProgress;
  bool _submitting = false;

  static const _typeOptions = <String, String>{
    'lecture_note': 'Lecture Note',
    'past_question': 'Past Question',
    'slide': 'Slide',
    'practical_manual': 'Practical Manual',
    'assignment': 'Assignment',
    'other': 'Other',
  };

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _yearCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'pdf', 'pptx', 'ppt', 'docx', 'doc', 'xlsx', 'png', 'jpg'
      ],
      withData: true, // mandatory for Flutter Web
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() => _pickedFile = result.files.first);
    }
  }

  String _mimeType(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'pptx':
        return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
      case 'ppt':
        return 'application/vnd.ms-powerpoint';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'doc':
        return 'application/msword';
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      default:
        return 'application/octet-stream';
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please pick a file before uploading.'),
        backgroundColor: AdminColors.warning,
      ));
      return;
    }

    setState(() {
      _submitting = true;
      _uploadProgress = 0;
    });

    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = _pickedFile!.name;
      final ext = filename.contains('.')
          ? filename.split('.').last.toLowerCase()
          : 'bin';
      final storagePath =
          'resources/$_selectedCourseId/${timestamp}_$filename';

      // Upload to Supabase Storage
      setState(() => _uploadProgress = 0.3);
      final downloadUrl = await SupabaseStorageService.uploadFile(
        bytes: _pickedFile!.bytes!,
        path: storagePath,
        mimeType: _mimeType(ext),
      );
      setState(() => _uploadProgress = 0.8);

      // POST to backend /resources
      await adminApi.post('/resources', data: {
        'title': _titleCtrl.text.trim(),
        if (_descCtrl.text.trim().isNotEmpty)
          'description': _descCtrl.text.trim(),
        'type': _selectedType,
        'courseId': _selectedCourseId,
        'fileUrl': downloadUrl,
        'fileType': ext,
        'fileSize': _pickedFile!.size,
        if (_yearCtrl.text.trim().isNotEmpty)
          'academicYear': _yearCtrl.text.trim(),
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('✅ Resource uploaded successfully!'),
          backgroundColor: AdminColors.success,
        ));
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _uploadProgress = null;
          _submitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Upload failed. Check your connection and try again.'),
          backgroundColor: AdminColors.error,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final deptsAsync = ref.watch(adminDepartmentsSharedProvider);

    return AlertDialog(
      title: const Text('Upload Resource'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),

                // Description (optional)
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Description (optional)'),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),

                // Resource Type
                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  decoration:
                      const InputDecoration(labelText: 'Resource Type'),
                  items: _typeOptions.entries
                      .map((e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedType = v),
                  validator: (v) => v == null ? 'Required' : null,
                ),
                const SizedBox(height: 12),

                // Department
                deptsAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) =>
                      const Text('Could not load departments.'),
                  data: (depts) => DropdownButtonFormField<String>(
                    initialValue: _selectedDeptId,
                    decoration:
                        const InputDecoration(labelText: 'Department'),
                    items: depts
                        .map((d) => DropdownMenuItem(
                              value: d.id,
                              child: Text(d.name),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() {
                      _selectedDeptId = v;
                      _selectedCourseId =
                          null; // reset course when dept changes
                    }),
                    validator: (v) => v == null ? 'Required' : null,
                  ),
                ),
                const SizedBox(height: 12),

                // Course (only shown when a department is selected)
                if (_selectedDeptId != null) ...[
                  ref
                      .watch(adminResourceCoursesProvider(_selectedDeptId!))
                      .when(
                        loading: () => const LinearProgressIndicator(),
                        error: (_, __) =>
                            const Text('Could not load courses.'),
                        data: (courses) =>
                            DropdownButtonFormField<String>(
                          initialValue: _selectedCourseId,
                          decoration:
                              const InputDecoration(labelText: 'Course'),
                          items: courses
                              .map((c) => DropdownMenuItem(
                                    value: c['id'] as String,
                                    child: Text(
                                        '${c['courseCode'] ?? c['course_code'] ?? ''} – ${c['title'] ?? ''}'),
                                  ))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedCourseId = v),
                          validator: (v) => v == null ? 'Required' : null,
                        ),
                      ),
                  const SizedBox(height: 12),
                ],

                // Academic Year (optional)
                TextFormField(
                  controller: _yearCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Academic Year (optional)',
                    hintText: '2024/2025',
                  ),
                ),
                const SizedBox(height: 16),

                // File picker row
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _submitting ? null : _pickFile,
                      icon: const Icon(Icons.attach_file, size: 16),
                      label: const Text('Pick File'),
                    ),
                    const SizedBox(width: 12),
                    if (_pickedFile != null)
                      Expanded(
                        child: Chip(
                          label: Text(
                            _pickedFile!.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onDeleted: _submitting
                              ? null
                              : () => setState(() => _pickedFile = null),
                        ),
                      )
                    else
                      const Text('No file selected',
                          style: TextStyle(
                              color: AdminColors.grey600, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        if (_uploadProgress != null) ...[
          // Show progress bar + percentage while uploading
          SizedBox(
            width: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(
                  value: _uploadProgress,
                  backgroundColor: AdminColors.grey300,
                  valueColor:
                      const AlwaysStoppedAnimation(AdminColors.primary),
                ),
                const SizedBox(height: 4),
                Text(
                  '${((_uploadProgress ?? 0) * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(
                      fontSize: 12, color: AdminColors.grey600),
                ),
              ],
            ),
          ),
        ] else ...[
          TextButton(
            onPressed: _submitting ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _submitting ? null : _submit,
            style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primary,
                foregroundColor: Colors.white),
            child: const Text('Upload'),
          ),
        ],
      ],
    );
  }
}

// ─── Pending card ─────────────────────────────────────────────────────────────

class _PendingCard extends StatelessWidget {
  final PendingResource resource;
  final void Function(bool approved, String? note) onReview;
  final VoidCallback onEdit;

  const _PendingCard({
    required this.resource,
    required this.onReview,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.insert_drive_file_outlined,
                  color: AdminColors.primary, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(resource.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 3),
                      Text(
                        '${resource.typeLabel}'
                        '${resource.academicYear != null ? ' • ${resource.academicYear}' : ''}'
                        '${resource.fileType != null ? ' • .${resource.fileType}' : ''}',
                        style: const TextStyle(
                            color: AdminColors.grey600, fontSize: 12),
                      ),
                    ]),
              ),
            ]),
            if (resource.description != null &&
                resource.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(resource.description!,
                  style: const TextStyle(
                      color: AdminColors.grey600, fontSize: 13)),
            ],
            const SizedBox(height: 14),
            Row(children: [
              // Preview button
              OutlinedButton.icon(
                onPressed: () async {
                  final uri = Uri.tryParse(resource.fileUrl);
                  if (uri != null) {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('File URL'),
                        content: SelectableText(resource.fileUrl),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close')),
                        ],
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.visibility_outlined, size: 16),
                label: const Text('View URL'),
              ),
              const SizedBox(width: 8),
              // Edit button
              OutlinedButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined,
                    size: 16, color: AdminColors.primary),
                label: const Text('Edit',
                    style: TextStyle(color: AdminColors.primary)),
                style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AdminColors.primary)),
              ),
              const Spacer(),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.success,
                    foregroundColor: Colors.white),
                icon: const Icon(Icons.check, size: 16),
                label: const Text('Approve'),
                onPressed: () => onReview(true, null),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                    foregroundColor: AdminColors.error,
                    side: const BorderSide(color: AdminColors.error)),
                icon: const Icon(Icons.close, size: 16),
                label: const Text('Reject'),
                onPressed: () => _showRejectDialog(context),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  void _showRejectDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reject Resource'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Provide a reason (optional):'),
          const SizedBox(height: 12),
          TextField(
            controller: ctrl,
            maxLines: 3,
            decoration: const InputDecoration(
                hintText: 'e.g. Poor quality, duplicate content...'),
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.error,
                foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(context);
              onReview(false, ctrl.text.trim());
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }
}

// ─── All Resource Card ────────────────────────────────────────────────────────

class _AllResourceCard extends StatefulWidget {
  final AllResource resource;
  final VoidCallback onEdit;
  final VoidCallback onStellarVerified;

  const _AllResourceCard({
    required this.resource,
    required this.onEdit,
    required this.onStellarVerified,
  });

  @override
  State<_AllResourceCard> createState() => _AllResourceCardState();
}

class _AllResourceCardState extends State<_AllResourceCard> {
  bool _verifying = false;

  Future<void> _stellarVerify(VoidCallback onDone) async {
    setState(() => _verifying = true);
    try {
      await adminApi.post('/resources/${widget.resource.id}/stellar-verify');
      onDone();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('✅ Resource verified on Stellar'),
        backgroundColor: AdminColors.success,
      ));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('❌ Stellar verification failed. Try again.'),
        backgroundColor: AdminColors.error,
      ));
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _showStellarVerifyDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.electric_bolt, color: Color(0xFF4F46E5), size: 22),
            SizedBox(width: 8),
            Text(
              'Verify Resource on Stellar',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title row
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        width: 110,
                        child: Text(
                          'Title',
                          style: TextStyle(
                            color: AdminColors.grey600,
                            fontSize: 13,
                            fontFamily: 'Nunito',
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          widget.resource.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            fontFamily: 'Nunito',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Type row
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        width: 110,
                        child: Text(
                          'Type',
                          style: TextStyle(
                            color: AdminColors.grey600,
                            fontSize: 13,
                            fontFamily: 'Nunito',
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          widget.resource.typeLabel,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            fontFamily: 'Nunito',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Academic Year row
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        width: 110,
                        child: Text(
                          'Academic Year',
                          style: TextStyle(
                            color: AdminColors.grey600,
                            fontSize: 13,
                            fontFamily: 'Nunito',
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          widget.resource.academicYear ?? '—',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            fontFamily: 'Nunito',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Status row
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        width: 110,
                        child: Text(
                          'Status',
                          style: TextStyle(
                            color: AdminColors.grey600,
                            fontSize: 13,
                            fontFamily: 'Nunito',
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          widget.resource.status.isNotEmpty
                              ? '${widget.resource.status[0].toUpperCase()}${widget.resource.status.substring(1)}'
                              : widget.resource.status,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            fontFamily: 'Nunito',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Preview button
                ElevatedButton.icon(
                  onPressed: () async {
                    final uri = Uri.tryParse(widget.resource.fileUrl);
                    if (uri != null) {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text(
                    'Preview Document',
                    style: TextStyle(fontFamily: 'Nunito'),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(height: 20),
                // Warning box
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: const Color(0xFFF59E0B), width: 1),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Icon(Icons.warning_amber_rounded,
                          color: Color(0xFFF59E0B), size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'This action is permanent. Once verified, the resource hash will be recorded on the Stellar blockchain and cannot be removed.',
                          style: TextStyle(
                            fontSize: 13,
                            fontFamily: 'Nunito',
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(fontFamily: 'Nunito'),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.electric_bolt, size: 16),
            label: const Text(
              '⚡ Verify on Stellar',
              style: TextStyle(fontFamily: 'Nunito'),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4F46E5),
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _stellarVerify(widget.onStellarVerified);
    }
  }

  Color _statusColor() {
    switch (widget.resource.status) {
      case 'approved':
        return AdminColors.success;
      case 'rejected':
        return AdminColors.error;
      default:
        return AdminColors.warning;
    }
  }

  String _statusLabel() {
    switch (widget.resource.status) {
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return 'Pending';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.insert_drive_file_outlined,
                color: AdminColors.primary, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.resource.title,
                      style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w700,
                          fontSize: 14)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        widget.resource.typeLabel,
                        style: const TextStyle(
                            fontFamily: 'Nunito',
                            color: AdminColors.grey600,
                            fontSize: 12),
                      ),
                      if (widget.resource.academicYear != null) ...[
                        const Text(' • ',
                            style: TextStyle(
                                color: AdminColors.grey600, fontSize: 12)),
                        Text(widget.resource.academicYear!,
                            style: const TextStyle(
                                fontFamily: 'Nunito',
                                color: AdminColors.grey600,
                                fontSize: 12)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Stellar verification badge or verify button
            if (widget.resource.stellarTxHash != null) ...[
              _StellarBadge(txHash: widget.resource.stellarTxHash!),
              const SizedBox(width: 12),
            ] else if (widget.resource.status == 'approved') ...[
              _verifying
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : OutlinedButton.icon(
                      onPressed: () => _showStellarVerifyDialog(),
                      icon: const Icon(Icons.electric_bolt, size: 16),
                      label: const Text('⚡ Verify on Stellar'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF4F46E5),
                        side: const BorderSide(color: Color(0xFF4F46E5)),
                      ),
                    ),
              const SizedBox(width: 12),
            ],
            // Status badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _statusColor().withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _statusLabel(),
                style: TextStyle(
                  fontFamily: 'Nunito',
                  color: _statusColor(),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Edit button
            OutlinedButton.icon(
              onPressed: widget.onEdit,
              icon: const Icon(Icons.edit_outlined,
                  size: 16, color: AdminColors.primary),
              label: const Text('Edit',
                  style: TextStyle(color: AdminColors.primary)),
              style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AdminColors.primary)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

class _StellarBadge extends StatelessWidget {
  final String txHash;
  const _StellarBadge({required this.txHash});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => launchUrl(
          Uri.parse('https://stellar.expert/explorer/testnet/tx/$txHash'),
          mode: LaunchMode.platformDefault),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFF4F46E5).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF4F46E5), width: 0.8),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.verified, size: 12, color: Color(0xFF4F46E5)),
            SizedBox(width: 4),
            Text(
              '⚡ Stellar Verified',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF4F46E5),
                fontFamily: 'Nunito',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Column(children: [
            Text(value,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: color)),
            Text(label,
                style: const TextStyle(
                    color: AdminColors.grey600, fontSize: 12)),
          ]),
        ),
      );
}

class _PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const _PageHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w700)),
          Text(subtitle,
              style: const TextStyle(color: AdminColors.grey600)),
        ],
      );
}
