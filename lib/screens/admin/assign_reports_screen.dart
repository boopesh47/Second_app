import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/department_model.dart';
import '../../models/report_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';
import '../../utilities/constants.dart';
import '../../utilities/helpers.dart';
import '../../widgets/state_widgets.dart';
import '../../widgets/status_widgets.dart';
import '../common/report_details_screen.dart';

class AssignReportsScreen extends StatefulWidget {
  const AssignReportsScreen({super.key});

  @override
  State<AssignReportsScreen> createState() => _AssignReportsScreenState();
}

class _AssignReportsScreenState extends State<AssignReportsScreen> {
  final _service = FirestoreService();
  String _status = 'ALL';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assign Reports')),
      body: StreamBuilder<List<ReportModel>>(
        stream: _service.watchAllReports(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) return ErrorStateView(message: 'Could not load reports. ${snapshot.error}');
          var reports = snapshot.data ?? [];
          if (_status != 'ALL') reports = reports.where((r) => r.status == _status).toList();
          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    for (final s in const ['ALL', 'PENDING', 'IN_PROGRESS', 'FIXED'])
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(s == 'ALL' ? 'All' : Helpers.statusLabel(s)),
                          selected: _status == s,
                          onSelected: (_) => setState(() => _status = s),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: reports.isEmpty
                    ? const EmptyStateView(icon: Icons.assignment_outlined, title: 'No reports', message: 'No reports match this filter.')
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: reports.length,
                        itemBuilder: (context, i) {
                          final r = reports[i];
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
                                      StatusBadge(status: r.status),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(r.category, style: const TextStyle(color: AppColors.primary, fontSize: 12)),
                                  const SizedBox(height: 6),
                                  Text('Department: ${r.assignedDepartmentName ?? 'Unassigned'}', style: const TextStyle(color: AppColors.textSecondary)),
                                  Text('Authority: ${r.assignedAuthorityName ?? 'Unassigned'}', style: const TextStyle(color: AppColors.textSecondary)),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      OutlinedButton.icon(
                                        onPressed: () => _showAssignDialog(r),
                                        icon: const Icon(Icons.assignment_ind_outlined),
                                        label: Text(r.assignedDepartmentId == null ? 'Assign' : 'Reassign'),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportDetailsScreen(reportId: r.id, allowStatusUpdate: true))),
                                        child: const Text('View details'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showAssignDialog(ReportModel report) async {
    final admin = context.read<AuthProvider>().profile;
    if (admin == null) return;
    final depts = await _service.watchDepartments().first;
    final users = await _service.watchAllUsers().first;
    final authorities = users.where((u) => u.role == AppConstants.roleAuthority && u.isActive).toList();
    String? deptId = report.assignedDepartmentId;
    String? deptName = report.assignedDepartmentName;
    String? authorityId = report.assignedAuthorityId;
    String? authorityName = report.assignedAuthorityName;

    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) {
          final filteredAuthorities = deptId == null ? authorities : authorities.where((a) => a.departmentId == deptId).toList();
          return AlertDialog(
            title: const Text('Assign Report'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: deptId,
                  decoration: const InputDecoration(labelText: 'Department'),
                  items: depts.where((d) => d.isActive).map((d) => DropdownMenuItem<String>(value: d.id, child: Text(d.name))).toList(),
                  onChanged: (v) {
                    setLocal(() {
                      deptId = v;
                      deptName = () { final m = depts.where((d) => d.id == v).map((d) => d.name).toList(); return m.isNotEmpty ? m.first : null; }();
                      // reset authority if not in dept
                      if (authorityId != null && !filteredAuthorities.any((a) => a.uid == authorityId)) {
                        // will be filtered below
                      }
                      final newFiltered = v == null ? authorities : authorities.where((a) => a.departmentId == v).toList();
                      if (!newFiltered.any((a) => a.uid == authorityId)) {
                        authorityId = null;
                        authorityName = null;
                      }
                    });
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: authorityId,
                  decoration: const InputDecoration(labelText: 'Authority (optional)'),
                  items: [
                    const DropdownMenuItem<String>(value: null, child: Text('Unassigned')),
                    ...filteredAuthorities.map((a) => DropdownMenuItem<String>(value: a.uid, child: Text('${a.name} (${a.departmentName ?? 'No dept'})'))),
                  ],
                  onChanged: (v) {
                    setLocal(() {
                      authorityId = v;
                      authorityName = () { final m = authorities.where((a) => a.uid == v).map((a) => a.name).toList(); return m.isNotEmpty ? m.first : null; }();
                    });
                  },
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  if (deptId == null || deptName == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a department.')));
                    return;
                  }
                  await _service.assignReport(
                    reportId: report.id,
                    departmentId: deptId!,
                    departmentName: deptName!,
                    authorityId: authorityId,
                    authorityName: authorityName,
                    actorId: admin.uid,
                  );
                  // Notify authority
                  if (authorityId != null) {
                    await _service.createNotification(
                      userId: authorityId!,
                      title: 'New report assigned',
                      message: 'Report "${report.title}" was assigned to you.',
                      type: 'assignment',
                      reportId: report.id,
                    );
                  }
                  // Notify citizen
                  await _service.createNotification(
                    userId: report.citizenId,
                    title: 'Report assigned',
                    message: 'Your report "${report.title}" was assigned to $deptName.',
                    type: 'assignment',
                    reportId: report.id,
                  );
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('Save Assignment'),
              ),
            ],
          );
        },
      ),
    );
  }
}

