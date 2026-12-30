import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utilities/app_mode.dart';
import '../utilities/constants.dart';
import '../widgets/state_widgets.dart';
import '../screens/auth/login_screen.dart';
import '../screens/citizen/citizen_home_screen.dart';
import '../screens/authority/authority_dashboard_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isLoading) {
          return const Scaffold(body: LoadingView(message: 'Checking your session...'));
        }

        final profile = auth.profile;
        if (profile == null) {
          return const LoginScreen();
        }

        if (!profile.isActive) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.block, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    const Text('Account deactivated', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Your account has been deactivated. Please contact the administrator.'),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => context.read<AuthProvider>().signOut(),
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        Widget child;
        switch (profile.role) {
          case AppConstants.roleAdmin:
            child = const AdminDashboardScreen();
            break;
          case AppConstants.roleAuthority:
            child = const AuthorityDashboardScreen();
            break;
          case AppConstants.roleCitizen:
          default:
            child = const CitizenHomeScreen();
        }

        if (!AppMode.isDemo) return child;
        return Stack(
          children: [
            child,
            Positioned(
              right: 12,
              bottom: 90,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(12),
                color: Colors.black87,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Demo:', style: TextStyle(color: Colors.white, fontSize: 12)),
                      const SizedBox(width: 6),
                      _roleBtn(context, 'Citizen', AppConstants.roleCitizen),
                      _roleBtn(context, 'Authority', AppConstants.roleAuthority),
                      _roleBtn(context, 'Admin', AppConstants.roleAdmin),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _roleBtn(BuildContext context, String label, String role) {
    return TextButton(
      onPressed: () => context.read<AuthProvider>().setDemoRole(role),
      style: TextButton.styleFrom(foregroundColor: Colors.white, minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 8)),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}
