import 'package:flutter/material.dart';

import 'app_cores.dart';
import 'telas/tela_splash.dart';

void main() {
  runApp(const TaskFlowApp());
}

class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppCores.fundo,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppCores.destaque,
          brightness: Brightness.dark,
        ),
      ),
      home: const TelaSplash(),
    );
  }
}
