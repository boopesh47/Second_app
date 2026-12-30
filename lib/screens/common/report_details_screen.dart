import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/report_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';
import '../../utilities/constants.dart';
import '../../utilities/helpers.dart';
import '../../widgets/state_widgets.dart';
import '../../widgets/status_widgets.dart';

class ReportDetailsScreen extends StatefulWidget {
  final String reportId;
  final bool publicView;
  final bool allowStatusUpdate;
  const ReportDetailsScreen({super.key, required this.reportId, this.publicView = false, this.allowStatusUpdate = false});

  @override
  State<ReportDetailsScreen> createState() => _ReportDetailsScreenState();
}

class _ReportDetailsScreenState extends State<ReportDetailsScreen> {
  final _service = FirestoreService();
  bool _updating = false;

  Future<void> _updateStatus(ReportModel report, String newStatus) async {
    final actor = context.read<AuthProvider>().profile;
    if (actor == null) return;
    final commentController = TextEditingController(text: report.resolutionComments ?? '');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update to '),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Add a resolution/update comment (optional):'),
            const SizedBox(height: 12),
            TextField(
              controller: commentController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Comment', alignLabelWithHint: true),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Update')),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _updating = true);
    try {
      await _service.updateReportStatus(
        reportId: report.id,
        newStatus: newStatus,
        actorId: actor.uid,
        resolutionComments: commentController.text.trim().isEmpty ? null : commentController.text.trim(),
      );
      // Notify citizen (best-effort)
      await _service.createNotification(
        userId: report.citizenId,
        title: 'Report status updated',
        message: 'Your report "" is now .',
        type: 'status_update',
        reportId: report.id,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status updated.'), backgroundColor: AppColors.success));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update: '), backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().profile;
    return Scaffold(
      appBar: AppBar(title: const Text('Report Details')),
      body: StreamBuilder<List<ReportModel>>(
        stream: _service.watchAllReports(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) return ErrorStateView(message: 'Could not load report. ');
          final matches = (snapshot.data ?? []).where((r) => r.id == widget.reportId).toList();
          if (matches.isEmpty) {
            return const EmptyStateView(icon: Icons.search_off, title: 'Report not found', message: 'This report may have been removed.');
          }
          final report = matches.first;

          final canUpdate = widget.allowStatusUpdate &&
              user != null &&
              (user.role == AppConstants.roleAdmin ||
                  (user.role == AppConstants.roleAuthority &&
                      (report.assignedAuthorityId == user.uid ||
                          (user.departmentId != null && user.departmentId == report.assignedDepartmentId))));

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (report.imageUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    report.imageUrl,
                    height: 260,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 220,
                      color: AppColors.primaryLight,
                      child: const Icon(Icons.broken_image_outlined, size: 48, color: AppColors.primary),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(report.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 8),
                  StatusBadge(status: report.status),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [CategoryChip(label: report.category)]),
              const SizedBox(height: 16),
              _detailTile(Icons.confirmation_number_outlined, 'Report ID', report.id),
              _detailTile(Icons.description_outlined, 'Description', report.description),
              _detailTile(Icons.place_outlined, 'Location',
                  report.addressNote?.isNotEmpty == true
                      ? '\n(, )'
                      : ', '),
              _detailTile(Icons.calendar_today_outlined, 'Submitted', Helpers.formatDate(report.createdAt)),
              _detailTile(Icons.apartment_outlined, 'Assigned department', report.assignedDepartmentName ?? 'Not assigned yet'),
              if (!widget.publicView)
                _detailTile(Icons.person_outline, 'Assigned authority', report.assignedAuthorityName ?? 'Not assigned yet'),
              _detailTile(Icons.comment_outlined, 'Resolution comments', report.resolutionComments?.isNotEmpty == true ? report.resolutionComments! : 'No comments yet'),
              const SizedBox(height: 12),
              if (canUpdate) ...[
                const Text('Update status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (report.status == AppConstants.statusPending)
                      ElevatedButton.icon(
                        onPressed: _updating ? null : () => _updateStatus(report, AppConstants.statusInProgress),
                        icon: const Icon(Icons.autorenew),
                        label: const Text('Mark In Progress'),
                      ),
                    if (report.status == AppConstants.statusInProgress)
                      ElevatedButton.icon(
                        onPressed: _updating ? null : () => _updateStatus(report, AppConstants.statusFixed),
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Mark Fixed'),
                      ),
                    if (report.status == AppConstants.statusPending)
                      OutlinedButton.icon(
                        onPressed: _updating ? null : () => _updateStatus(report, AppConstants.statusFixed),
                        icon: const Icon(Icons.task_alt),
                        label: const Text('Mark Fixed Directly'),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              const Text('Status history', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: _service.watchStatusHistory(report.id),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator());
                  final items = snap.data ?? [];
                  if (items.isEmpty) return const Text('No history yet.', style: TextStyle(color: AppColors.textSecondary));
                  return Column(
                    children: items.map((h) {
                      final status = (h['status'] ?? '') as String;
                      final note = (h['note'] ?? '') as String;
                      final ts = h['createdAt'];
                      final date = ts is Timestamp ? ts.toDate() : null;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.circle, size: 12, color: _statusColor(status)),
                        title: Text(Helpers.statusLabel(status)),
                        subtitle: Text(note.isEmpty ? Helpers.formatDate(date) : '\n'),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _detailTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 14, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case AppConstants.statusPending:
        return AppColors.pending;
      case AppConstants.statusInProgress:
        return AppColors.inProgress;
      case AppConstants.statusFixed:
        return AppColors.fixed;
      default:
        return AppColors.textSecondary;
    }
  }
}


