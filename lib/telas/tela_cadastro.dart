import 'package:flutter/material.dart';

import '../app_cores.dart';
import '../dados/usuario_dao.dart';

class TelaCadastro extends StatefulWidget {
  const TelaCadastro({super.key});

  @override
  State<TelaCadastro> createState() => _TelaCadastroState();
}

class _TelaCadastroState extends State<TelaCadastro> {
  final dao = UsuarioDao();
  final nomeController = TextEditingController();
  final emailController = TextEditingController();
  final senhaController = TextEditingController();
  final confirmacaoController = TextEditingController();

  bool salvando = false;

  @override
  void dispose() {
    nomeController.dispose();
    emailController.dispose();
    senhaController.dispose();
    confirmacaoController.dispose();
    super.dispose();
  }

  Future<void> criar() async {
    final nome = nomeController.text.trim();
    final email = emailController.text.trim();
    final senha = senhaController.text;

    if (nome.isEmpty || email.isEmpty || senha.isEmpty) {
      avisar('Preencha todos os campos.');
      return;
    }

    if (!email.contains('@')) {
      avisar('Informe um e-mail válido.');
      return;
    }

    if (senha.length < 6) {
      avisar('A senha precisa ter pelo menos 6 caracteres.');
      return;
    }

    if (senha != confirmacaoController.text) {
      avisar('As senhas não são iguais.');
      return;
    }

    setState(() => salvando = true);

    if (await dao.emailJaUsado(email)) {
      if (!mounted) return;
      setState(() => salvando = false);
      avisar('Já existe uma conta com esse e-mail.');
      return;
    }

    await dao.cadastrar(nome, email, senha);
    if (!mounted) return;
    Navigator.of(context).pop(email.toLowerCase());
  }

  void avisar(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  color: AppCores.texto,
                ),
                const Text(
                  'Criar conta',
                  style: TextStyle(
                    color: AppCores.texto,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _campo('Nome', nomeController, Icons.person_outline),
            _campo('E-mail', emailController, Icons.mail_outline),
            _campo('Senha', senhaController, Icons.lock_outline, oculto: true),
            _campo(
              'Confirmar senha',
              confirmacaoController,
              Icons.lock_outline,
              oculto: true,
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: salvando ? null : criar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppCores.destaque,
                  foregroundColor: AppCores.fundo,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Criar conta',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _campo(
    String rotulo,
    TextEditingController controller,
    IconData icone, {
    bool oculto = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rotulo,
            style: const TextStyle(color: AppCores.textoSuave, fontSize: 13),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            obscureText: oculto,
            style: const TextStyle(color: AppCores.texto),
            decoration: InputDecoration(
              prefixIcon: Icon(icone, color: AppCores.textoSuave, size: 20),
              filled: true,
              fillColor: AppCores.campo,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 16,
                horizontal: 16,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppCores.borda),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppCores.destaque),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
