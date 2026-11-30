import 'package:flutter/material.dart';

import '../app_cores.dart';
import '../dados/tarefa.dart';

Color corDaSituacao(Tarefa tarefa) {
  switch (tarefa.situacao) {
    case 'concluida':
      return AppCores.verde;
    case 'andamento':
      return AppCores.laranja;
    case 'atrasada':
      return AppCores.vermelho;
    default:
      return AppCores.azul;
  }
}

class CartaoTarefa extends StatelessWidget {
  final Tarefa tarefa;
  final VoidCallback aoTocar;
  final bool destacado;

  const CartaoTarefa({
    super.key,
    required this.tarefa,
    required this.aoTocar,
    this.destacado = false,
  });

  @override
  Widget build(BuildContext context) {
    final cor = corDaSituacao(tarefa);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppCores.campo,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: aoTocar,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: destacado ? cor : AppCores.borda,
                width: destacado ? 1.4 : 1,
              ),
            ),
            padding: const EdgeInsets.fromLTRB(0, 14, 16, 14),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 38,
                  decoration: BoxDecoration(
                    color: cor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tarefa.titulo,
                        style: TextStyle(
                          color: tarefa.concluida
                              ? AppCores.textoSuave
                              : AppCores.texto,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          decoration: tarefa.concluida
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tarefa.linhaResumo,
                        style: const TextStyle(
                          color: AppCores.textoSuave,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: cor,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TituloSecao extends StatelessWidget {
  final String texto;
  final Color? cor;

  const TituloSecao({super.key, required this.texto, this.cor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Text(
        texto.toUpperCase(),
        style: TextStyle(
          color: cor ?? AppCores.textoSuave,
          fontSize: 11,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class CabecalhoTela extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final IconData icone;
  final VoidCallback? aoTocarIcone;

  /// Botão opcional mostrado à esquerda do ícone (ex.: perfil).
  final Widget? extra;

  const CabecalhoTela({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.icone,
    this.aoTocarIcone,
    this.extra,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  color: AppCores.texto,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitulo,
                style: const TextStyle(
                  color: AppCores.textoSuave,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        if (extra != null) ...[
          extra!,
          const SizedBox(width: 10),
        ],
        Material(
          color: AppCores.campo,
          shape: const CircleBorder(
            side: BorderSide(color: AppCores.borda),
          ),
          child: InkWell(
            onTap: aoTocarIcone,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(icone, color: AppCores.destaque, size: 20),
            ),
          ),
        ),
      ],
    );
  }
}
