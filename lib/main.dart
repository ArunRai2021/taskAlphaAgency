import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:warranty_keeper/src/providers/auth_provider.dart';

import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],
      child: const MyApp(),
    ),
  );
}
