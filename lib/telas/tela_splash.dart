import 'package:flutter/material.dart';

import '../app_cores.dart';
import '../widgets/logo_taskflow.dart';
import 'tela_login.dart';

class TelaSplash extends StatefulWidget {
  const TelaSplash({super.key});

  @override
  State<TelaSplash> createState() => _TelaSplashState();
}

class _TelaSplashState extends State<TelaSplash> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), abrirLogin);
  }

  void abrirLogin() {
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const TelaLogin()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LogoTaskFlow(tamanho: 120),
                  SizedBox(height: 36),
                  Text(
                    'TaskFlow',
                    style: TextStyle(
                      color: AppCores.texto,
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Seu tempo, no seu ritmo.',
                    style: TextStyle(
                      color: AppCores.textoSuave,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const Positioned(
              left: 24,
              bottom: 24,
              child: Text(
                'ORGANIZANDO SEU DIA',
                style: TextStyle(
                  color: AppCores.textoSuave,
                  fontSize: 11,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
