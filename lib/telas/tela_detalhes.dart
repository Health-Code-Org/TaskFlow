import 'package:flutter/material.dart';

import '../app_cores.dart';
import '../dados/tarefa.dart';
import '../dados/tarefa_dao.dart';
import '../datas.dart';
import '../widgets/cartao_tarefa.dart';
import 'tela_nova_tarefa.dart';

class TelaDetalhes extends StatefulWidget {
  final Tarefa tarefa;

  const TelaDetalhes({super.key, required this.tarefa});

  @override
  State<TelaDetalhes> createState() => _TelaDetalhesState();
}

class _TelaDetalhesState extends State<TelaDetalhes> {
  final dao = TarefaDao();
  late Tarefa tarefa;

  @override
  void initState() {
    super.initState();
    tarefa = widget.tarefa;
  }

  Future<void> recarregar() async {
    final todas = await dao.listarTodas();
    final atual = todas.where((t) => t.id == tarefa.id);

    if (!mounted) return;
    if (atual.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => tarefa = atual.first);
  }

  Future<void> alternarConcluida() async {
    await dao.marcarConcluida(tarefa.id!, !tarefa.concluida);
    await recarregar();
  }

  Future<void> editar() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TelaNovaTarefa(dia: tarefa.inicio, tarefa: tarefa),
      ),
    );
    await recarregar();
  }

  Future<void> confirmarRemocao() async {
    final remover = await showDialog<bool>(
      context: context,
      builder: (context) => _DialogoRemover(titulo: tarefa.titulo),
    );

    if (remover != true) return;

    await dao.remover(tarefa.id!);
    if (!mounted) return;
    Navigator.of(context).pop();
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
                  'Detalhes da tarefa',
                  style: TextStyle(
                    color: AppCores.texto,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            CartaoTarefa(tarefa: tarefa, aoTocar: () {}, destacado: true),
            const SizedBox(height: 18),
            _linha(Icons.schedule, 'Horário',
                '${horaMinuto(tarefa.inicio)} — ${horaMinuto(tarefa.termino)}'),
            _linha(Icons.calendar_month_outlined, 'Data',
                '${nomeDiaSemana(tarefa.inicio)}, ${tarefa.inicio.day} de ${nomeMes(tarefa.inicio)}'),
            _linha(Icons.place_outlined, 'Local',
                tarefa.local.isEmpty ? 'Não informado' : tarefa.local),
            _linha(Icons.folder_outlined, 'Categoria', tarefa.categoria),
            _linha(Icons.flag_outlined, 'Prioridade', tarefa.prioridade),
            _linha(Icons.notifications_none, 'Lembrete',
                tarefa.lembrete ? 'Ativo, 30 min antes' : 'Inativo'),
            const SizedBox(height: 22),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: alternarConcluida,
                icon: Icon(
                  tarefa.concluida ? Icons.undo : Icons.check,
                  size: 20,
                ),
                label: Text(
                  tarefa.concluida
                      ? 'Reabrir tarefa'
                      : 'Marcar como concluída',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppCores.destaque,
                  foregroundColor: AppCores.fundo,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: editar,
                icon: const Icon(Icons.edit_outlined, size: 19),
                label: const Text('Editar tarefa'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppCores.texto,
                  side: const BorderSide(color: AppCores.borda),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 52,
              child: TextButton.icon(
                onPressed: confirmarRemocao,
                icon: const Icon(Icons.delete_outline, size: 19),
                label: const Text('Remover tarefa'),
                style: TextButton.styleFrom(
                  foregroundColor: AppCores.vermelho,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _linha(IconData icone, String rotulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 18, color: AppCores.textoSuave),
          const SizedBox(width: 12),
          SizedBox(
            width: 88,
            child: Text(
              rotulo,
              style: const TextStyle(
                color: AppCores.textoSuave,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(color: AppCores.texto, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogoRemover extends StatelessWidget {
  final String titulo;

  const _DialogoRemover({required this.titulo});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppCores.campo,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppCores.vermelho),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppCores.vermelho.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.delete_outline,
                color: AppCores.vermelho,
                size: 22,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Remover esta tarefa?',
              style: TextStyle(
                color: AppCores.texto,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Esta ação não poderá ser desfeita. "$titulo" será removida da sua agenda.',
              style: const TextStyle(
                color: AppCores.textoSuave,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(true),
                icon: const Icon(Icons.delete_outline, size: 19),
                label: const Text('Sim, remover'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppCores.vermelho,
                  foregroundColor: AppCores.fundo,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: TextButton.styleFrom(foregroundColor: AppCores.texto),
                child: const Text('Cancelar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
