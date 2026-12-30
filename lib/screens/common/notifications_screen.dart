import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/notification_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';
import '../../utilities/helpers.dart';
import '../../widgets/state_widgets.dart';
import 'report_details_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().profile;
    final service = FirestoreService();
    if (user == null) return const Scaffold(body: LoadingView());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () => service.markAllNotificationsRead(user.uid),
            child: const Text('Mark all read', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: StreamBuilder<List<AppNotification>>(
        stream: service.watchNotifications(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) return ErrorStateView(message: 'Could not load notifications. ');
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const EmptyStateView(
              icon: Icons.notifications_none_outlined,
              title: 'No notifications',
              message: 'Updates about your reports and assignments will appear here.',
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final n = items[i];
              return ListTile(
                tileColor: n.isRead ? null : AppColors.primaryLight.withOpacity(0.4),
                leading: CircleAvatar(
                  backgroundColor: n.isRead ? AppColors.border : AppColors.primaryLight,
                  child: Icon(
                    n.isRead ? Icons.notifications_outlined : Icons.notifications_active,
                    color: AppColors.primary,
                  ),
                ),
                title: Text(n.title, style: TextStyle(fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700)),
                subtitle: Text('\n'),
                isThreeLine: true,
                onTap: () async {
                  await service.markNotificationRead(n.id);
                  if (n.reportId != null && context.mounted) {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReportDetailsScreen(reportId: n.reportId!)));
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
