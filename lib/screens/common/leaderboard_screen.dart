import 'package:flutter/material.dart';
import '../../models/report_model.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';
import '../../utilities/constants.dart';
import '../../widgets/state_widgets.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();
    return Scaffold(
      appBar: AppBar(title: const Text('City Fix-Rate Leaderboard')),
      body: StreamBuilder<List<ReportModel>>(
        stream: service.watchAllReports(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView(message: 'Loading leaderboard...');
          if (snapshot.hasError) return ErrorStateView(message: 'Could not load leaderboard. ');
          final reports = snapshot.data ?? [];
          final total = reports.length;
          final fixed = reports.where((r) => r.status == AppConstants.statusFixed).length;
          final pending = reports.where((r) => r.status == AppConstants.statusPending).length;
          final inProgress = reports.where((r) => r.status == AppConstants.statusInProgress).length;
          final rate = total == 0 ? 0.0 : (fixed / total) * 100;

          // Department-wise
          final Map<String, List<ReportModel>> byDept = {};
          for (final r in reports) {
            final name = (r.assignedDepartmentName != null && r.assignedDepartmentName!.isNotEmpty)
                ? r.assignedDepartmentName!
                : 'Unassigned';
            byDept.putIfAbsent(name, () => []).add(r);
          }
          final deptRows = byDept.entries.map((e) {
            final t = e.value.length;
            final f = e.value.where((r) => r.status == AppConstants.statusFixed).length;
            final p = e.value.where((r) => r.status == AppConstants.statusPending).length;
            final ip = e.value.where((r) => r.status == AppConstants.statusInProgress).length;
            final r = t == 0 ? 0.0 : (f / t) * 100;
            return _DeptStat(name: e.key, total: t, fixed: f, pending: p, inProgress: ip, rate: r);
          }).toList();
          deptRows.sort((a, b) => b.rate.compareTo(a.rate));

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: AppColors.primary,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text('Overall City Fix Rate', style: TextStyle(color: Colors.white70, fontSize: 14)),
                      const SizedBox(height: 8),
                      Text('%', style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Fixed  of  reports', style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _miniStat('Total', '', AppColors.primary)),
                  const SizedBox(width: 8),
                  Expanded(child: _miniStat('Fixed', '', AppColors.fixed)),
                  const SizedBox(width: 8),
                  Expanded(child: _miniStat('In Progress', '', AppColors.inProgress)),
                  const SizedBox(width: 8),
                  Expanded(child: _miniStat('Pending', '', AppColors.pending)),
                ],
              ),
              const SizedBox(height: 20),
              const Text('Department-wise Performance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (deptRows.isEmpty)
                const EmptyStateView(icon: Icons.leaderboard_outlined, title: 'No data yet', message: 'Department performance will appear when reports are submitted and assigned.')
              else
                ...deptRows.asMap().entries.map((entry) {
                  final i = entry.key;
                  final d = entry.value;
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: i == 0 ? AppColors.primary : AppColors.primaryLight,
                        child: Text('', style: TextStyle(color: i == 0 ? Colors.white : AppColors.primary, fontWeight: FontWeight.bold)),
                      ),
                      title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('Total:   •  Fixed:   •  In progress:   •  Pending: '),
                      trailing: Text('%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                    ),
                  );
                }),
              const SizedBox(height: 12),
              const Text(
                'Fix Rate = (Fixed Reports / Total Reports) × 100. Rankings are calculated from verified report data.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _miniStat(String label, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _DeptStat {
  final String name;
  final int total;
  final int fixed;
  final int pending;
  final int inProgress;
  final double rate;
  _DeptStat({required this.name, required this.total, required this.fixed, required this.pending, required this.inProgress, required this.rate});
}
