import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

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
      // Português do Brasil nos calendários, relógios e botões do sistema,
      // com horário no formato 24 h.
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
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
