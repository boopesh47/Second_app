import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../models/report_model.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';
import '../../utilities/constants.dart';
import '../../utilities/helpers.dart';
import '../../widgets/state_widgets.dart';
import 'report_details_screen.dart';

class AccessibilityMapScreen extends StatefulWidget {
  const AccessibilityMapScreen({super.key});

  @override
  State<AccessibilityMapScreen> createState() => _AccessibilityMapScreenState();
}

class _AccessibilityMapScreenState extends State<AccessibilityMapScreen> {
  final _service = FirestoreService();
  String _status = 'ALL';
  String _category = 'ALL';

  Color _colorFor(String status) {
    switch (status) {
      case AppConstants.statusPending:
        return AppColors.pending;
      case AppConstants.statusInProgress:
        return AppColors.inProgress;
      case AppConstants.statusFixed:
        return AppColors.fixed;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accessibility Map')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final s in const ['ALL', 'PENDING', 'IN_PROGRESS', 'FIXED'])
                  ChoiceChip(
                    label: Text(s == 'ALL' ? 'All' : Helpers.statusLabel(s)),
                    selected: _status == s,
                    onSelected: (_) => setState(() => _status = s),
                  ),
                DropdownButton<String>(
                  value: _category,
                  underline: const SizedBox(),
                  items: [
                    const DropdownMenuItem(value: 'ALL', child: Text('All categories')),
                    ...AppConstants.categories.map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis))),
                  ],
                  onChanged: (v) => setState(() => _category = v ?? 'ALL'),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                _LegendDot(color: AppColors.pending, label: 'Pending'),
                SizedBox(width: 12),
                _LegendDot(color: AppColors.inProgress, label: 'In Progress'),
                SizedBox(width: 12),
                _LegendDot(color: AppColors.fixed, label: 'Fixed'),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ReportModel>>(
              stream: _service.watchAllReports(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView(message: 'Loading map...');
                if (snapshot.hasError) return ErrorStateView(message: 'Could not load map data. ');
                var reports = snapshot.data ?? [];
                if (_status != 'ALL') reports = reports.where((r) => r.status == _status).toList();
                if (_category != 'ALL') reports = reports.where((r) => r.category == _category).toList();

                final markers = reports
                    .where((r) => r.latitude != 0.0 || r.longitude != 0.0)
                    .map((r) => Marker(
                          point: LatLng(r.latitude, r.longitude),
                          width: 44,
                          height: 44,
                          child: GestureDetector(
                            onTap: () => _showReportPreview(r),
                            child: Icon(Icons.location_pin, color: _colorFor(r.status), size: 44),
                          ),
                        ))
                    .toList();

                final center = markers.isNotEmpty ? markers.first.point : const LatLng(20.5937, 78.9629); // India center fallback

                return FlutterMap(
                  options: MapOptions(
                    initialCenter: center,
                    initialZoom: markers.isNotEmpty ? 13 : 4,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.accessmap.app',
                    ),
                    MarkerLayer(markers: markers),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showReportPreview(ReportModel r) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(r.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(r.category, style: const TextStyle(color: AppColors.primary)),
            const SizedBox(height: 6),
            Text(r.description, maxLines: 3, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            Text('Status: ', style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReportDetailsScreen(reportId: r.id, publicView: true)));
                },
                child: const Text('View details'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
