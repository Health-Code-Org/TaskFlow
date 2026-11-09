import 'package:flutter/material.dart';

import '../app_cores.dart';
import '../conta_teste.dart';
import '../widgets/logo_taskflow.dart';

class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  final emailController = TextEditingController();
  final senhaController = TextEditingController();
  bool senhaVisivel = false;

  @override
  void dispose() {
    emailController.dispose();
    senhaController.dispose();
    super.dispose();
  }

  void entrar() {
    final email = emailController.text.trim();
    final senha = senhaController.text;

    if (email.isEmpty || senha.isEmpty) {
      mostrarAviso('Preencha o e-mail e a senha.');
      return;
    }

    if (!email.contains('@')) {
      mostrarAviso('Informe um e-mail válido.');
      return;
    }

    if (email.toLowerCase() != ContaTeste.email || senha != ContaTeste.senha) {
      mostrarAviso('E-mail ou senha incorretos.');
      return;
    }

    mostrarAviso('Login realizado.');
  }

  void mostrarAviso(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LogoTaskFlow(tamanho: 86),
              const SizedBox(height: 28),
              const Text(
                'Bem-vindo!',
                style: TextStyle(
                  color: AppCores.texto,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Entre para retomar sua agenda exatamente de onde parou.',
                style: TextStyle(
                  color: AppCores.textoSuave,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),
              rotulo('E-mail'),
              const SizedBox(height: 8),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: AppCores.texto),
                decoration: decoracaoCampo(
                  dica: 'seuemail@exemplo.com',
                  icone: Icons.mail_outline,
                ),
              ),
              const SizedBox(height: 18),
              rotulo('Senha'),
              const SizedBox(height: 8),
              TextField(
                controller: senhaController,
                obscureText: !senhaVisivel,
                style: const TextStyle(color: AppCores.texto),
                decoration: decoracaoCampo(
                  dica: 'Digite sua senha',
                  icone: Icons.lock_outline,
                  sufixo: IconButton(
                    onPressed: () {
                      setState(() {
                        senhaVisivel = !senhaVisivel;
                      });
                    },
                    icon: Icon(
                      senhaVisivel ? Icons.visibility_off : Icons.visibility,
                      color: AppCores.textoSuave,
                      size: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () => mostrarAviso('Recuperação de senha em breve.'),
                  child: const Text(
                    'Esqueci minha senha',
                    style: TextStyle(
                      color: AppCores.texto,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: entrar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppCores.destaque,
                    foregroundColor: AppCores.fundo,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_forward, size: 20),
                      SizedBox(width: 10),
                      Text(
                        'Entrar',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  const Text(
                    'Ainda não tem conta?',
                    style: TextStyle(color: AppCores.textoSuave, fontSize: 14),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () => mostrarAviso('Cadastro em breve.'),
                    child: const Text(
                      'Criar conta',
                      style: TextStyle(
                        color: AppCores.texto,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget rotulo(String texto) {
    return Text(
      texto,
      style: const TextStyle(color: AppCores.textoSuave, fontSize: 13),
    );
  }

  InputDecoration decoracaoCampo({
    required String dica,
    required IconData icone,
    Widget? sufixo,
  }) {
    return InputDecoration(
      hintText: dica,
      hintStyle: const TextStyle(color: AppCores.textoSuave),
      prefixIcon: Icon(icone, color: AppCores.textoSuave, size: 20),
      suffixIcon: sufixo,
      filled: true,
      fillColor: AppCores.campo,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppCores.borda),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppCores.destaque),
      ),
    );
  }
}
