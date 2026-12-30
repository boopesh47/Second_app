import 'package:flutter/material.dart';
import '../../models/report_model.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';
import '../../utilities/constants.dart';
import '../../utilities/helpers.dart';
import '../../widgets/state_widgets.dart';
import '../../widgets/status_widgets.dart';
import '../common/report_details_screen.dart';

class PublicFeedScreen extends StatefulWidget {
  const PublicFeedScreen({super.key});

  @override
  State<PublicFeedScreen> createState() => _PublicFeedScreenState();
}

class _PublicFeedScreenState extends State<PublicFeedScreen> {
  String _status = 'ALL';
  String _category = 'ALL';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();
    return Scaffold(
      appBar: AppBar(title: const Text('Community Reports')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              decoration: const InputDecoration(hintText: 'Search reports...', prefixIcon: Icon(Icons.search)),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                for (final s in const ['ALL', 'PENDING', 'IN_PROGRESS', 'FIXED'])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(s == 'ALL' ? 'All statuses' : Helpers.statusLabel(s)),
                      selected: _status == s,
                      onSelected: (_) => setState(() => _status = s),
                    ),
                  ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _category,
                  underline: const SizedBox(),
                  items: [
                    const DropdownMenuItem(value: 'ALL', child: Text('All categories')),
                    ...AppConstants.categories.map((c) => DropdownMenuItem(value: c, child: Text(c))),
                  ],
                  onChanged: (v) => setState(() => _category = v ?? 'ALL'),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ReportModel>>(
              stream: service.watchAllReports(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingView(message: 'Loading community reports...');
                }
                if (snapshot.hasError) return ErrorStateView(message: 'Could not load reports. ');
                var reports = snapshot.data ?? [];
                if (_status != 'ALL') reports = reports.where((r) => r.status == _status).toList();
                if (_category != 'ALL') reports = reports.where((r) => r.category == _category).toList();
                if (_query.isNotEmpty) {
                  reports = reports.where((r) {
                    final hay = '   '.toLowerCase();
                    return hay.contains(_query);
                  }).toList();
                }
                if (reports.isEmpty) {
                  return const EmptyStateView(icon: Icons.public_off_outlined, title: 'No reports found', message: 'Try changing filters or check back later.');
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reports.length,
                  itemBuilder: (context, i) {
                    final r = reports[i];
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReportDetailsScreen(reportId: r.id, publicView: true))),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (r.imageUrl.isNotEmpty)
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                                child: Image.network(r.imageUrl, height: 180, width: double.infinity, fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(height: 180, color: AppColors.primaryLight, child: const Icon(Icons.image_outlined, size: 48, color: AppColors.primary))),
                              ),
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: Text(r.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
                                      StatusBadge(status: r.status),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  CategoryChip(label: r.category),
                                  const SizedBox(height: 8),
                                  Text(r.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textSecondary)),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      const Icon(Icons.place_outlined, size: 14, color: AppColors.textSecondary),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          r.addressNote?.isNotEmpty == true ? r.addressNote! : 'Lat , Lng ',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(Helpers.formatShortDate(r.createdAt), style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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
