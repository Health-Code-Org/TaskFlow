import 'package:flutter/material.dart';

class LogoTaskFlow extends StatelessWidget {
  final double tamanho;

  const LogoTaskFlow({super.key, this.tamanho = 96});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo_taskflow.webp',
      width: tamanho,
      height: tamanho,
      fit: BoxFit.contain,
    );
  }
}
