import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noverthinker/config/themes/dark_theme.dart';
import 'injection_container.dart' as di;
import 'features/agent/presentation/pages/agent_home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize dependencies
  await di.init();
  
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NoverThinker',
      debugShowCheckedModeBanner: false,
      theme: getDarkTheme(), // ← Llamando a la función getDarkTheme()
      home: const AgentHomePage(), // ← Points to AgentHomePage with bottom nav
    );
  }
}