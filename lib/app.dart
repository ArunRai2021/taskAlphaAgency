import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:warranty_keeper/src/providers/auth_provider.dart';
import 'package:warranty_keeper/src/screen/dashboard_screen.dart';
import 'package:warranty_keeper/src/screen/login_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WarrantyKeeper',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.isLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return auth.isAuthenticated
              ? const DashboardScreen()
              : const LoginScreen();
        },
      ),
    );
  }
}
