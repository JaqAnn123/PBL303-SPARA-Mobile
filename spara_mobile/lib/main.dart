import 'package:flutter/material.dart';

import 'pages/dasbor.dart';
import 'pages/login.dart';
import 'pages/onboarding.dart';
import 'services/api_client.dart';
import 'services/notification_center.dart';
import 'services/session.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Session.instance.load();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool _handlingUnauthorized = false;

  @override
  void initState() {
    super.initState();
    ApiClient.instance.onUnauthorized = _handleUnauthorized;
  }

  @override
  void dispose() {
    if (ApiClient.instance.onUnauthorized == _handleUnauthorized) {
      ApiClient.instance.onUnauthorized = null;
    }
    super.dispose();
  }

  Future<void> _handleUnauthorized() async {
    if (_handlingUnauthorized) return;
    _handlingUnauthorized = true;
    try {
      NotificationCenter.instance.stop();
      await Session.instance.clear();
      _navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginPage()),
        (_) => false,
      );
    } finally {
      _handlingUnauthorized = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = Session.instance;
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Spara Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: session.hasSession
          ? DasborPage(user: session.user)
          : const OnboardingPage(),
    );
  }
}
