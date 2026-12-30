import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/report_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../utilities/constants.dart';
import '../../widgets/report_card.dart';
import '../../widgets/state_widgets.dart';
import '../common/report_details_screen.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  String _status = 'ALL';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().profile;
    final service = FirestoreService();
    if (user == null) return const Scaffold(body: LoadingView());

    return Scaffold(
      appBar: AppBar(title: const Text('My Reports')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by title, category, or report ID...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                for (final s in const ['ALL', 'PENDING', 'IN_PROGRESS', 'FIXED'])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(s == 'ALL' ? 'All' : s == 'IN_PROGRESS' ? 'In Progress' : s[0] + s.substring(1).toLowerCase()),
                      selected: _status == s,
                      onSelected: (_) => setState(() => _status = s),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ReportModel>>(
              stream: service.watchReportsByCitizen(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingView(message: 'Loading your reports...');
                }
                if (snapshot.hasError) return ErrorStateView(message: 'Could not load reports. ');
                var reports = snapshot.data ?? [];
                if (_status != 'ALL') reports = reports.where((r) => r.status == _status).toList();
                if (_query.isNotEmpty) {
                  reports = reports.where((r) {
                    final hay = '   '.toLowerCase();
                    return hay.contains(_query);
                  }).toList();
                }
                if (reports.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.assignment_outlined,
                    title: 'No reports found',
                    message: 'Reports you submit will appear here so you can track their progress.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reports.length,
                  itemBuilder: (context, i) {
                    final r = reports[i];
                    return ReportCard(
                      report: r,
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReportDetailsScreen(reportId: r.id))),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
