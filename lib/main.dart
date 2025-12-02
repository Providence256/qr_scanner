import 'package:flutter/material.dart';

import 'package:qrcode_scanner/features/auth/presentation/login_page.dart';
import 'package:qrcode_scanner/themes/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QR Code Scanner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.appTheme,
      home: const LoginPage(),
    );
  }
}
