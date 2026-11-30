import 'package:flutter/material.dart';

import '../app_cores.dart';
import '../dados/tarefa.dart';
import '../dados/tarefa_dao.dart';
import '../datas.dart';
import '../widgets/cartao_tarefa.dart';
import 'tela_detalhes.dart';

class TelaPendentes extends StatefulWidget {
  const TelaPendentes({super.key});

  @override
  State<TelaPendentes> createState() => _TelaPendentesState();
}

class _TelaPendentesState extends State<TelaPendentes> {
  final dao = TarefaDao();

  List<Tarefa> tarefas = [];
  bool porPrioridade = false;
  bool carregando = true;

  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    final encontradas = await dao.listarPendentes();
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

  List<Tarefa> ordenar(List<Tarefa> lista) {
    final copia = [...lista];

    if (porPrioridade) {
      const peso = {'Alta': 0, 'Média': 1, 'Baixa': 2};
      copia.sort((a, b) {
        final comparacao =
            (peso[a.prioridade] ?? 3).compareTo(peso[b.prioridade] ?? 3);
        return comparacao != 0 ? comparacao : a.inicio.compareTo(b.inicio);
      });
    } else {
      copia.sort((a, b) => a.inicio.compareTo(b.inicio));
    }

    return copia;
  }

  @override
  Widget build(BuildContext context) {
    final atrasadas =
        ordenar(tarefas.where((t) => t.situacao == 'atrasada').toList());
    final deHoje = ordenar(
      tarefas
          .where((t) =>
              t.situacao != 'atrasada' && mesmoDia(t.inicio, DateTime.now()))
          .toList(),
    );

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: carregar,
        color: AppCores.destaque,
        backgroundColor: AppCores.campo,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            CabecalhoTela(
              titulo: 'Pendentes',
              subtitulo: '${tarefas.length} tarefas para organizar',
              icone: porPrioridade ? Icons.flag : Icons.sort,
              aoTocarIcone: () {
                setState(() => porPrioridade = !porPrioridade);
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
              Row(
                children: [
                  _contador(
                    '${atrasadas.length}',
                    'ATRASADAS',
                    AppCores.vermelho,
                  ),
                  const SizedBox(width: 12),
                  _contador('${deHoje.length}', 'PARA HOJE', AppCores.azul),
                ],
              ),
              const SizedBox(height: 18),
              if (atrasadas.isNotEmpty) ...[
                const TituloSecao(
                  texto: 'Atrasadas',
                  cor: AppCores.vermelho,
                ),
                ...atrasadas.map(
                  (t) => CartaoTarefa(
                    tarefa: t,
                    aoTocar: () => abrir(t),
                    destacado: true,
                  ),
                ),
              ],
              if (deHoje.isNotEmpty) ...[
                const TituloSecao(texto: 'Hoje'),
                ...deHoje.map(
                  (t) => CartaoTarefa(tarefa: t, aoTocar: () => abrir(t)),
                ),
              ],
              if (atrasadas.isEmpty && deHoje.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 50),
                  child: Center(
                    child: Text(
                      'Nada pendente por aqui.',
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

  Widget _contador(String numero, String rotulo, Color cor) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: AppCores.campo,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cor.withValues(alpha: 0.6)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              numero,
              style: TextStyle(
                color: cor,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              rotulo,
              style: const TextStyle(
                color: AppCores.textoSuave,
                fontSize: 10,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
