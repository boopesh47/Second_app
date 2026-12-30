import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/report_model.dart';
import '../../theme/app_colors.dart';
import '../../utilities/constants.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/report_card.dart';
import '../../widgets/state_widgets.dart';
import '../common/report_details_screen.dart';
import '../common/notifications_screen.dart';
import 'report_submission_screen.dart';
import 'my_reports_screen.dart';
import 'public_feed_screen.dart';
import 'citizen_profile_screen.dart';
import '../common/accessibility_map_screen.dart';
import '../common/leaderboard_screen.dart';

class CitizenHomeScreen extends StatefulWidget {
  const CitizenHomeScreen({super.key});

  @override
  State<CitizenHomeScreen> createState() => _CitizenHomeScreenState();
}

class _CitizenHomeScreenState extends State<CitizenHomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _CitizenDashboardTab(),
      const MyReportsScreen(),
      const PublicFeedScreen(),
      const CitizenProfileScreen(),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: 'My Reports'),
          NavigationDestination(icon: Icon(Icons.public_outlined), selectedIcon: Icon(Icons.public), label: 'Community'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReportSubmissionScreen()));
              },
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('Report Issue'),
            )
          : null,
    );
  }
}

class _CitizenDashboardTab extends StatelessWidget {
  const _CitizenDashboardTab();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.profile;
    final service = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('AccessMap'),
        actions: [
          IconButton(
            tooltip: 'Map',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AccessibilityMapScreen())),
            icon: const Icon(Icons.map_outlined),
          ),
          IconButton(
            tooltip: 'Leaderboard',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LeaderboardScreen())),
            icon: const Icon(Icons.leaderboard_outlined),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen())),
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
      body: StreamBuilder<List<ReportModel>>(
        stream: service.watchAllReports(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView(message: 'Loading dashboard...');
          }
          if (snapshot.hasError) {
            return ErrorStateView(message: 'Could not load reports. ');
          }
          final all = snapshot.data ?? [];
          final mine = all.where((r) => r.citizenId == user?.uid).toList();
          final total = all.length;
          final fixed = all.where((r) => r.status == AppConstants.statusFixed).length;
          final pending = all.where((r) => r.status == AppConstants.statusPending).length;
          final recent = all.take(5).toList();

          return RefreshIndicator(
            onRefresh: () async => auth.refreshProfile(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Hello,  👋',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Help make public spaces accessible for everyone.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth > 700;
                    final cards = [
                      StatCard(label: 'Total Reported', value: '', icon: Icons.report_outlined, color: AppColors.primary),
                      StatCard(label: 'Fixed Reports', value: '', icon: Icons.check_circle_outline, color: AppColors.fixed),
                      StatCard(label: 'Pending Reports', value: '', icon: Icons.schedule_outlined, color: AppColors.pending),
                      StatCard(label: 'My Reports', value: '', icon: Icons.person_pin_circle_outlined, color: AppColors.info),
                    ];
                    if (wide) {
                      return Row(
                        children: cards.map((c) => Expanded(child: Padding(padding: const EdgeInsets.only(right: 8), child: c))).toList(),
                      );
                    }
                    return GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.25,
                      children: cards,
                    );
                  },
                ),
                const SizedBox(height: 20),
                Card(
                  color: AppColors.primaryLight,
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.lightbulb_outline, color: AppColors.primary, size: 32),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Accessibility matters', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                              SizedBox(height: 4),
                              Text(
                                'Small barriers can block big opportunities. Reporting a broken ramp or blocked footpath helps create inclusive communities.',
                                style: TextStyle(color: AppColors.textPrimary, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Recent Community Reports'),
                const SizedBox(height: 8),
                if (recent.isEmpty)
                  const EmptyStateView(
                    icon: Icons.inbox_outlined,
                    title: 'No reports yet',
                    message: 'Be the first to report an accessibility barrier in your area.',
                  )
                else
                  ...recent.map((r) => ReportCard(
                        report: r,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => ReportDetailsScreen(reportId: r.id)),
                        ),
                      )),
              ],
            ),
          );
        },
      ),
    );
  }
}
