import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../../../core/constants/api_constants.dart';

class ModerationScreen extends ConsumerStatefulWidget {
  const ModerationScreen({super.key});

  @override
  ConsumerState<ModerationScreen> createState() => _ModerationScreenState();
}

class _ModerationScreenState extends ConsumerState<ModerationScreen> {
  List<Map<String, dynamic>> _resources = [];
  bool _loading = true;
  String? _error;

  // Track which resource ids currently have an in-flight review call
  final Set<String> _reviewingIds = {};

  @override
  void initState() {
    super.initState();
    _fetchPending();
  }

  Future<void> _fetchPending() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final resp = await ref
          .read(apiClientProvider)
          .get(ApiConstants.pendingResources);
      final body = resp.data as Map<String, dynamic>;
      final data = (body['data'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      setState(() {
        _resources = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load pending resources. Please try again.';
        _loading = false;
      });
    }
  }

  Future<void> _approve(Map<String, dynamic> resource) async {
    final id = resource['id']?.toString() ?? '';
    setState(() => _reviewingIds.add(id));
    try {
      await ref.read(apiClientProvider).patch(
        ApiConstants.reviewResource(id),
        data: {'status': 'approved'},
      );
      setState(() {
        _resources.removeWhere((r) => r['id']?.toString() == id);
        _reviewingIds.remove(id);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Resource approved',
                style: TextStyle(fontFamily: 'Nunito')),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      setState(() => _reviewingIds.remove(id));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Approval failed: ${e.toString()}',
                style: const TextStyle(fontFamily: 'Nunito')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _reject(Map<String, dynamic> resource) async {
    final id = resource['id']?.toString() ?? '';
    final reasonController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Resource',
            style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Optionally provide a reason for rejection:',
              style: TextStyle(
                  fontFamily: 'Nunito',
                  color: AppColors.textSecondary,
                  fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              style: const TextStyle(fontFamily: 'Nunito'),
              decoration: const InputDecoration(
                hintText: 'e.g. Duplicate, low quality content…',
                hintStyle: TextStyle(fontFamily: 'Nunito'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(fontFamily: 'Nunito')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style:
                ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Reject',
                style: TextStyle(fontFamily: 'Nunito')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final reason = reasonController.text.trim();
    setState(() => _reviewingIds.add(id));
    try {
      final body = <String, dynamic>{'status': 'rejected'};
      if (reason.isNotEmpty) body['reviewNote'] = reason;

      await ref.read(apiClientProvider).patch(
        ApiConstants.reviewResource(id),
        data: body,
      );
      setState(() {
        _resources.removeWhere((r) => r['id']?.toString() == id);
        _reviewingIds.remove(id);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Resource rejected',
                style: TextStyle(fontFamily: 'Nunito')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      setState(() => _reviewingIds.remove(id));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Rejection failed: ${e.toString()}',
                style: const TextStyle(fontFamily: 'Nunito')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  String _formatFileSize(dynamic bytes) {
    if (bytes == null) return '';
    final b = bytes is int ? bytes : int.tryParse(bytes.toString()) ?? 0;
    if (b < 1024) return '${b}B';
    if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(1)} KB';
    return '${(b / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _formatDate(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    try {
      final dt = DateTime.parse(iso).toLocal();
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.navyDark,
        title: const Text(
          'Resource Moderation',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh',
            onPressed: _fetchPending,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 48),
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(
                fontFamily: 'Nunito',
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _fetchPending,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry',
                  style: TextStyle(fontFamily: 'Nunito')),
            ),
          ],
        ),
      );
    }

    if (_resources.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline, color: Colors.green, size: 72),
            SizedBox(height: 16),
            Text(
              'No resources pending review. 🎉',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _resources.length,
      itemBuilder: (context, index) {
        return _ResourceCard(
          resource: _resources[index],
          isReviewing:
              _reviewingIds.contains(_resources[index]['id']?.toString()),
          onApprove: () => _approve(_resources[index]),
          onReject: () => _reject(_resources[index]),
          formatFileSize: _formatFileSize,
          formatDate: _formatDate,
        );
      },
    );
  }
}

class _ResourceCard extends StatelessWidget {
  final Map<String, dynamic> resource;
  final bool isReviewing;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final String Function(dynamic) formatFileSize;
  final String Function(String?) formatDate;

  const _ResourceCard({
    required this.resource,
    required this.isReviewing,
    required this.onApprove,
    required this.onReject,
    required this.formatFileSize,
    required this.formatDate,
  });

  @override
  Widget build(BuildContext context) {
    final title = resource['title']?.toString() ?? 'Untitled';
    final description = resource['description']?.toString();
    final type = resource['type']?.toString() ?? '';
    final fileUrl = resource['fileUrl']?.toString() ?? '';
    final fileSize = resource['fileSize'];
    final course = resource['course'] as Map?;
    final uploader = resource['uploader'] as Map?;
    final createdAt = resource['createdAt']?.toString();

    final courseName = course?['name']?.toString();
    final uploaderName = uploader?['fullName']?.toString();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),

            // Description
            if (description != null && description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 13,
                  color: AppColors.textHint,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            const SizedBox(height: 10),

            // Type + course chips
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (type.isNotEmpty)
                  _Chip(
                    label: type.toUpperCase(),
                    color: AppColors.primaryLight,
                  ),
                if (courseName != null && courseName.isNotEmpty)
                  _Chip(label: courseName, color: AppColors.cyan),
              ],
            ),

            const SizedBox(height: 10),

            // Uploader + date
            Row(
              children: [
                const Icon(Icons.person_outline,
                    size: 14, color: AppColors.textHint),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    uploaderName ?? 'Unknown',
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      color: AppColors.textHint,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.calendar_today_outlined,
                    size: 14, color: AppColors.textHint),
                const SizedBox(width: 4),
                Text(
                  formatDate(createdAt),
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),

            // File size
            if (fileSize != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.attach_file,
                      size: 14, color: AppColors.textHint),
                  const SizedBox(width: 4),
                  Text(
                    formatFileSize(fileSize),
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 14),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 10),

            // Action buttons
            Row(
              children: [
                // Preview
                OutlinedButton.icon(
                  onPressed: fileUrl.isNotEmpty
                      ? () async {
                          final uri = Uri.parse(fileUrl);
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri,
                                mode: LaunchMode.externalApplication);
                          }
                        }
                      : null,
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text('Preview',
                      style: TextStyle(fontFamily: 'Nunito', fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                  ),
                ),
                const SizedBox(width: 8),

                // Approve
                ElevatedButton.icon(
                  onPressed: isReviewing ? null : onApprove,
                  icon: isReviewing
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.check_circle_outline, size: 16),
                  label: const Text('Approve',
                      style: TextStyle(fontFamily: 'Nunito', fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    elevation: 0,
                  ),
                ),
                const SizedBox(width: 8),

                // Reject
                ElevatedButton.icon(
                  onPressed: isReviewing ? null : onReject,
                  icon: const Icon(Icons.cancel_outlined, size: 16),
                  label: const Text('Reject',
                      style: TextStyle(fontFamily: 'Nunito', fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;

  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
