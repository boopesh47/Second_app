class AppMode {
  // Run with: flutter run --dart-define=DEMO_MODE=true
  static const bool demoFromEnv = bool.fromEnvironment('DEMO_MODE', defaultValue: false);
  static bool _runtimeDemo = false;

  static bool get isDemo => demoFromEnv || _runtimeDemo;
  static void enableRuntimeDemo() => _runtimeDemo = true;
}
