import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'theme/app_theme.dart';
import 'screens/common/splash_screen.dart';
import 'utilities/app_mode.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? firebaseError;
  if (!AppMode.isDemo) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e) {
      firebaseError = e.toString();
    }
  }
  runApp(AccessMapApp(firebaseError: firebaseError));
}

class AccessMapApp extends StatelessWidget {
  final String? firebaseError;
  const AccessMapApp({super.key, this.firebaseError});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'AccessMap',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: (firebaseError != null && !AppMode.isDemo)
            ? FirebaseConfigScreen(error: firebaseError!)
            : const SplashScreen(),
      ),
    );
  }
}

class FirebaseConfigScreen extends StatelessWidget {
  final String error;
  const FirebaseConfigScreen({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 32),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Firebase Configuration Required',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'AccessMap uses Firebase Authentication, Cloud Firestore, and Firebase Storage. '
                      'Firebase is not configured yet, so cloud features cannot run.',
                    ),
                    const SizedBox(height: 12),
                    const Text('To configure:', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    const Text('1. Create a Firebase project at console.firebase.google.com'),
                    const Text('2. Enable Email/Password Authentication'),
                    const Text('3. Create a Cloud Firestore database'),
                    const Text('4. Enable Firebase Storage'),
                    const Text('5. Run: flutterfire configure'),
                    const Text('6. Replace lib/firebase_options.dart with generated values'),
                    const Text('7. Add android/app/google-services.json for Android'),
                    const SizedBox(height: 16),
                    const Text('Error details:', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    SelectableText(error, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          AppMode.enableRuntimeDemo();
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(builder: (_) => const _DemoLauncher()),
                          );
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Open UI Demo (no Firebase)'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Demo mode shows sample data for UI review only. It does not connect to Firebase.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoLauncher extends StatelessWidget {
  const _DemoLauncher();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],
      child: MaterialApp(
        title: 'AccessMap Demo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
