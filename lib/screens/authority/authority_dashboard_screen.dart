import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/report_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';
import '../../utilities/constants.dart';
import '../../widgets/report_card.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/state_widgets.dart';
import '../common/report_details_screen.dart';
import '../common/notifications_screen.dart';
import '../common/accessibility_map_screen.dart';
import '../common/leaderboard_screen.dart';

class AuthorityDashboardScreen extends StatefulWidget {
  const AuthorityDashboardScreen({super.key});

  @override
  State<AuthorityDashboardScreen> createState() => _AuthorityDashboardScreenState();
}

class _AuthorityDashboardScreenState extends State<AuthorityDashboardScreen> {
  String _status = 'ALL';

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.profile;
    final service = FirestoreService();
    if (user == null) return const Scaffold(body: LoadingView());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Authority Dashboard'),
        actions: [
          IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccessibilityMapScreen())), icon: const Icon(Icons.map_outlined)),
          IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderboardScreen())), icon: const Icon(Icons.leaderboard_outlined)),
          IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())), icon: const Icon(Icons.notifications_outlined)),
          IconButton(onPressed: () => context.read<AuthProvider>().signOut(), icon: const Icon(Icons.logout)),
        ],
      ),
      body: StreamBuilder<List<ReportModel>>(
        stream: service.watchReportsForAuthority(authorityId: user.uid, departmentId: user.departmentId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView(message: 'Loading assigned reports...');
          if (snapshot.hasError) return ErrorStateView(message: 'Could not load reports. ');
          final all = snapshot.data ?? [];
          final pending = all.where((r) => r.status == AppConstants.statusPending).length;
          final inProgress = all.where((r) => r.status == AppConstants.statusInProgress).length;
          final fixed = all.where((r) => r.status == AppConstants.statusFixed).length;
          var filtered = all;
          if (_status != 'ALL') filtered = filtered.where((r) => r.status == _status).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Welcome, ', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                user.departmentName != null ? 'Department: ' : 'No department assigned yet. Contact admin.',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: MediaQuery.of(context).size.width > 700 ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.25,
                children: [
                  StatCard(label: 'Assigned', value: '', icon: Icons.assignment_outlined, color: AppColors.primary),
                  StatCard(label: 'Pending', value: '', icon: Icons.schedule, color: AppColors.pending),
                  StatCard(label: 'In Progress', value: '', icon: Icons.autorenew, color: AppColors.inProgress),
                  StatCard(label: 'Fixed', value: '', icon: Icons.check_circle, color: AppColors.fixed),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Assigned Reports', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final s in const ['ALL', 'PENDING', 'IN_PROGRESS', 'FIXED'])
                    ChoiceChip(
                      label: Text(s == 'ALL' ? 'All' : (s == 'IN_PROGRESS' ? 'In Progress' : s[0] + s.substring(1).toLowerCase())),
                      selected: _status == s,
                      onSelected: (_) => setState(() => _status = s),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (filtered.isEmpty)
                const EmptyStateView(icon: Icons.inbox_outlined, title: 'No reports', message: 'Reports assigned to your department will appear here.')
              else
                ...filtered.map((r) => ReportCard(
                      report: r,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportDetailsScreen(reportId: r.id, allowStatusUpdate: true))),
                    )),
            ],
          );
        },
      ),
    );
  }
}
