import 'package:flutter/material.dart';

import '../app_cores.dart';
import '../dados/tarefa.dart';
import '../dados/tarefa_dao.dart';
import '../widgets/cartao_tarefa.dart';
import 'tela_detalhes.dart';

class TelaLembretes extends StatefulWidget {
  const TelaLembretes({super.key});

  @override
  State<TelaLembretes> createState() => _TelaLembretesState();
}

class _TelaLembretesState extends State<TelaLembretes> {
  final dao = TarefaDao();

  List<Tarefa> tarefas = [];
  bool soAltaPrioridade = false;
  bool carregando = true;

  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    final encontradas = await dao.listarComLembrete();
    if (!mounted) return;
    setState(() {
      tarefas = encontradas;
      carregando = false;
    });
  }

  Future<void> abrir(Tarefa tarefa) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => TelaDetalhes(tarefa: tarefa)),
    );
    await carregar();
  }

  @override
  Widget build(BuildContext context) {
    final agora = DateTime.now();

    var lista = tarefas;
    if (soAltaPrioridade) {
      lista = lista.where((t) => t.prioridade == 'Alta').toList();
    }

    final proximos = lista
        .where((t) =>
            !t.concluida &&
            t.inicio.isAfter(agora) &&
            t.inicio.difference(agora) > const Duration(minutes: 60))
        .toList();

    final agora60 = lista
        .where((t) =>
            !t.concluida &&
            t.inicio.isAfter(agora) &&
            t.inicio.difference(agora) <= const Duration(minutes: 60))
        .toList();

    final emAberto = lista
        .where((t) => !t.concluida && !t.inicio.isAfter(agora))
        .toList();

    final concluidos = lista.where((t) => t.concluida).toList();
    final altas = lista.where((t) => t.prioridade == 'Alta').length;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: carregar,
        color: AppCores.destaque,
        backgroundColor: AppCores.campo,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            CabecalhoTela(
              titulo: 'Lembretes',
              subtitulo: '$altas itens de alta prioridade',
              icone: soAltaPrioridade
                  ? Icons.filter_alt
                  : Icons.filter_alt_outlined,
              aoTocarIcone: () {
                setState(() => soAltaPrioridade = !soAltaPrioridade);
              },
            ),
            const SizedBox(height: 18),
            if (carregando)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: Center(
                  child: CircularProgressIndicator(color: AppCores.destaque),
                ),
              )
            else ...[
              if (agora60.isNotEmpty) ...[
                TituloSecao(
                  texto:
                      'Atenção · em ${agora60.first.inicio.difference(agora).inMinutes} minutos',
                  cor: AppCores.laranja,
                ),
                ...agora60.map(
                  (t) => CartaoTarefa(
                    tarefa: t,
                    aoTocar: () => abrir(t),
                    destacado: true,
                  ),
                ),
              ],
              if (emAberto.isNotEmpty) ...[
                const TituloSecao(texto: 'Em aberto'),
                ...emAberto.map(
                  (t) => CartaoTarefa(tarefa: t, aoTocar: () => abrir(t)),
                ),
              ],
              if (proximos.isNotEmpty) ...[
                const TituloSecao(texto: 'Próximos'),
                ...proximos.map(
                  (t) => CartaoTarefa(tarefa: t, aoTocar: () => abrir(t)),
                ),
              ],
              if (concluidos.isNotEmpty) ...[
                const TituloSecao(texto: 'Concluídos'),
                ...concluidos.map(
                  (t) => CartaoTarefa(tarefa: t, aoTocar: () => abrir(t)),
                ),
              ],
              if (lista.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 50),
                  child: Center(
                    child: Text(
                      'Nenhum lembrete ativo.',
                      style: TextStyle(
                        color: AppCores.textoSuave,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
