import 'package:flutter/material.dart';

import '../app_cores.dart';
import '../dados/sessao.dart';
import '../telas/tela_login.dart';

/// Círculo com a inicial do usuário logado. Ao tocar, mostra nome, e-mail
/// e o botão de sair da conta.
class BotaoPerfil extends StatelessWidget {
  const BotaoPerfil({super.key});

  String get _inicial {
    final nome = Sessao.usuario?.nome.trim() ?? '';
    return nome.isEmpty ? '?' : nome[0].toUpperCase();
  }

  void _abrirPerfil(BuildContext context) {
    final usuario = Sessao.usuario;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppCores.campo,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (contextoPainel) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _circulo(tamanho: 52, fonte: 22),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            usuario?.nome ?? '',
                            style: const TextStyle(
                              color: AppCores.texto,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            usuario?.email ?? '',
                            style: const TextStyle(
                              color: AppCores.textoSuave,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () => _sair(context),
                    icon: const Icon(Icons.logout, size: 20),
                    label: const Text(
                      'Sair da conta',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppCores.vermelho,
                      side: const BorderSide(color: AppCores.vermelho),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _sair(BuildContext context) {
    Sessao.encerrar();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const TelaLogin()),
      (rota) => false,
    );
  }

  Widget _circulo({required double tamanho, required double fonte}) {
    return Container(
      width: tamanho,
      height: tamanho,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppCores.azul,
        shape: BoxShape.circle,
        border: Border.all(color: AppCores.borda),
      ),
      child: Text(
        _inicial,
        style: TextStyle(
          color: Colors.white,
          fontSize: fonte,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: () => _abrirPerfil(context),
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: 'Perfil',
          child: _circulo(tamanho: 42, fonte: 17),
        ),
      ),
    );
  }
}
