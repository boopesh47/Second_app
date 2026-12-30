import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/report_model.dart';
import '../../models/user_model.dart';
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
import 'manage_users_screen.dart';
import 'manage_departments_screen.dart';
import 'assign_reports_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _AdminOverviewTab(),
      const AssignReportsScreen(),
      const ManageUsersScreen(),
      const ManageDepartmentsScreen(),
    ];
    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Overview'),
          NavigationDestination(icon: Icon(Icons.assignment_ind_outlined), selectedIcon: Icon(Icons.assignment_ind), label: 'Assign'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Users'),
          NavigationDestination(icon: Icon(Icons.apartment_outlined), selectedIcon: Icon(Icons.apartment), label: 'Departments'),
        ],
      ),
    );
  }
}

class _AdminOverviewTab extends StatelessWidget {
  const _AdminOverviewTab();

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccessibilityMapScreen())), icon: const Icon(Icons.map_outlined)),
          IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderboardScreen())), icon: const Icon(Icons.leaderboard_outlined)),
          IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())), icon: const Icon(Icons.notifications_outlined)),
          IconButton(onPressed: () => context.read<AuthProvider>().signOut(), icon: const Icon(Icons.logout)),
        ],
      ),
      body: StreamBuilder<List<ReportModel>>(
        stream: service.watchAllReports(),
        builder: (context, reportSnap) {
          return StreamBuilder<List<AppUser>>(
            stream: service.watchAllUsers(),
            builder: (context, userSnap) {
              if (reportSnap.connectionState == ConnectionState.waiting || userSnap.connectionState == ConnectionState.waiting) {
                return const LoadingView(message: 'Loading admin dashboard...');
              }
              if (reportSnap.hasError) return ErrorStateView(message: 'Error: ');
              if (userSnap.hasError) return ErrorStateView(message: 'Error: ');
              final reports = reportSnap.data ?? [];
              final users = userSnap.data ?? [];
              final totalUsers = users.length;
              final citizens = users.where((u) => u.role == AppConstants.roleCitizen).length;
              final authorities = users.where((u) => u.role == AppConstants.roleAuthority).length;
              final totalReports = reports.length;
              final pending = reports.where((r) => r.status == AppConstants.statusPending).length;
              final inProgress = reports.where((r) => r.status == AppConstants.statusInProgress).length;
              final fixed = reports.where((r) => r.status == AppConstants.statusFixed).length;
              final fixRate = totalReports == 0 ? 0.0 : (fixed / totalReports) * 100;
              final recent = reports.take(8).toList();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Welcome, ', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Monitor reports, manage users, and track city accessibility performance.', style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: MediaQuery.of(context).size.width > 900 ? 4 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.25,
                    children: [
                      StatCard(label: 'Total Users', value: '', icon: Icons.groups_outlined, color: AppColors.primary),
                      StatCard(label: 'Citizens', value: '', icon: Icons.person_outline, color: AppColors.info),
                      StatCard(label: 'Authorities', value: '', icon: Icons.badge_outlined, color: Colors.teal),
                      StatCard(label: 'Total Reports', value: '', icon: Icons.report_outlined, color: AppColors.primaryDark),
                      StatCard(label: 'Pending', value: '', icon: Icons.schedule, color: AppColors.pending),
                      StatCard(label: 'In Progress', value: '', icon: Icons.autorenew, color: AppColors.inProgress),
                      StatCard(label: 'Fixed', value: '', icon: Icons.check_circle, color: AppColors.fixed),
                      StatCard(label: 'Fix Rate', value: '%', icon: Icons.insights, color: Colors.purple),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text('Recent Reports', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  if (recent.isEmpty)
                    const EmptyStateView(icon: Icons.inbox_outlined, title: 'No reports yet', message: 'Submitted reports will appear here.')
                  else
                    ...recent.map((r) => ReportCard(
                          report: r,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportDetailsScreen(reportId: r.id, allowStatusUpdate: true))),
                        )),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
