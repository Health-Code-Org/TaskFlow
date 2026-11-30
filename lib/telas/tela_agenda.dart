import 'package:flutter/material.dart';

import '../app_cores.dart';
import '../dados/tarefa.dart';
import '../dados/tarefa_dao.dart';
import '../datas.dart';
import '../widgets/botao_perfil.dart';
import '../widgets/calendario_mes.dart';
import '../widgets/cartao_tarefa.dart';
import 'tela_busca.dart';
import 'tela_detalhes.dart';
import 'tela_nova_tarefa.dart';
import 'tela_periodo.dart';

class TelaAgenda extends StatefulWidget {
  final VoidCallback aoAbrirLembretes;

  const TelaAgenda({super.key, required this.aoAbrirLembretes});

  @override
  State<TelaAgenda> createState() => _TelaAgendaState();
}

class _TelaAgendaState extends State<TelaAgenda> {
  final dao = TarefaDao();

  String modo = 'Dia';
  DateTime diaSelecionado = soData(DateTime.now());
  DateTime mesVisivel = soData(DateTime.now());
  DateTime? inicioPeriodo;
  DateTime? fimPeriodo;

  /// Na visão Semana: true mostra a semana inteira; false, só o dia escolhido.
  bool semanaToda = true;

  List<Tarefa> tarefas = [];
  List<DateTime> diasComTarefa = [];
  bool carregando = true;

  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    setState(() => carregando = true);

    final List<Tarefa> encontradas;
    switch (modo) {
      case 'Mês':
        encontradas = await dao.listarPorMes(mesVisivel);
        break;
      case 'Semana':
        final inicio = primeiroDiaDaSemana(diaSelecionado);
        encontradas = await dao.listarPorIntervalo(
          inicio,
          inicio.add(const Duration(days: 7)),
        );
        break;
      case 'Período':
        encontradas = await dao.listarPorIntervalo(
          inicioPeriodo ?? diaSelecionado,
          (fimPeriodo ?? diaSelecionado).add(const Duration(days: 1)),
        );
        break;
      default:
        encontradas = await dao.listarPorDia(diaSelecionado);
    }

    final dias = await dao.diasComTarefa(mesVisivel);

    if (!mounted) return;
    setState(() {
      tarefas = encontradas;
      diasComTarefa = dias;
      carregando = false;
    });
  }

  Future<void> abrirDetalhes(Tarefa tarefa) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => TelaDetalhes(tarefa: tarefa)),
    );
    await carregar();
  }

  Future<void> abrirNovaTarefa() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TelaNovaTarefa(dia: diaSelecionado),
      ),
    );
    await carregar();
  }

  Future<void> abrirBusca() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const TelaBusca()),
    );
    await carregar();
  }

  Future<void> trocarModo(String novo) async {
    if (novo == 'Período') {
      final intervalo = await Navigator.of(context).push<List<DateTime>>(
        MaterialPageRoute(
          builder: (context) => TelaPeriodo(mesInicial: mesVisivel),
        ),
      );

      if (intervalo == null) return;
      setState(() {
        inicioPeriodo = intervalo.first;
        fimPeriodo = intervalo.last;
        modo = 'Período';
      });
    } else {
      setState(() {
        modo = novo;
        if (novo == 'Semana') semanaToda = true;
      });
    }

    await carregar();
  }

  String get titulo {
    switch (modo) {
      case 'Mês':
        final nome = nomeMes(mesVisivel);
        return '${nome[0].toUpperCase()}${nome.substring(1)} ${mesVisivel.year}';
      case 'Semana':
        final ehAtual = mesmoDia(
          primeiroDiaDaSemana(diaSelecionado),
          primeiroDiaDaSemana(DateTime.now()),
        );
        return ehAtual ? 'Esta semana' : 'Semana';
      case 'Período':
        return 'Período escolhido';
      default:
        return '${nomeDiaSemana(diaSelecionado)}, ${diaSelecionado.day}';
    }
  }

  String get subtitulo {
    switch (modo) {
      case 'Mês':
        final prioridades =
            tarefas.where((t) => t.prioridade == 'Alta' && !t.concluida).length;
        return '${tarefas.length} tarefas · $prioridades prioridades';
      case 'Semana':
        final inicio = primeiroDiaDaSemana(diaSelecionado);
        final fim = inicio.add(const Duration(days: 6));
        return '${inicio.day}–${fim.day} de ${nomeMes(fim)}';
      case 'Período':
        if (inicioPeriodo == null || fimPeriodo == null) return '';
        return '${diaEMes(inicioPeriodo!)} até ${diaEMes(fimPeriodo!)}';
      default:
        return '${nomeMes(diaSelecionado)} de ${diaSelecionado.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: carregar,
        color: AppCores.destaque,
        backgroundColor: AppCores.campo,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            CabecalhoTela(
              titulo: titulo,
              subtitulo: subtitulo,
              icone: modo == 'Mês' ? Icons.notifications_none : Icons.search,
              aoTocarIcone:
                  modo == 'Mês' ? widget.aoAbrirLembretes : abrirBusca,
              extra: const BotaoPerfil(),
            ),
            const SizedBox(height: 18),
            _seletorDeModo(),
            const SizedBox(height: 16),
            if (carregando)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: Center(
                  child: CircularProgressIndicator(color: AppCores.destaque),
                ),
              )
            else ...[
              if (modo == 'Mês') ..._conteudoMes(),
              if (modo == 'Semana') ..._conteudoSemana(),
              if (modo == 'Dia') ..._conteudoDia(),
              if (modo == 'Período') ..._conteudoPeriodo(),
              const SizedBox(height: 8),
              _botaoAdicionar(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _seletorDeModo() {
    return Container(
      decoration: BoxDecoration(
        color: AppCores.campo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppCores.borda),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: modo,
          isExpanded: true,
          dropdownColor: AppCores.campo,
          icon: const Icon(Icons.expand_more, color: AppCores.textoSuave),
          style: const TextStyle(color: AppCores.texto, fontSize: 14),
          items: const [
            DropdownMenuItem(value: 'Dia', child: Text('Dia')),
            DropdownMenuItem(value: 'Semana', child: Text('Semana')),
            DropdownMenuItem(value: 'Mês', child: Text('Mês')),
            DropdownMenuItem(value: 'Período', child: Text('Personalizado')),
          ],
          selectedItemBuilder: (context) {
            return ['Dia', 'Semana', 'Mês', 'Personalizado'].map((texto) {
              return Row(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 17,
                    color: AppCores.textoSuave,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    texto,
                    style: const TextStyle(
                      color: AppCores.texto,
                      fontSize: 14,
                    ),
                  ),
                ],
              );
            }).toList();
          },
          onChanged: (valor) {
            if (valor != null) trocarModo(valor);
          },
        ),
      ),
    );
  }

  List<Widget> _conteudoDia() {
    final concluidas = tarefas.where((t) => t.concluida).length;
    final total = tarefas.length;
    final porcentagem = total == 0 ? 0 : (concluidas * 100 / total).round();

    return [
      Container(
        decoration: BoxDecoration(
          color: AppCores.campo,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppCores.verde.withValues(alpha: 0.6)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$concluidas de $total concluídas',
                  style: const TextStyle(
                    color: AppCores.texto,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$porcentagem%',
                  style: const TextStyle(
                    color: AppCores.verde,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : concluidas / total,
                minHeight: 6,
                backgroundColor: AppCores.borda,
                valueColor: const AlwaysStoppedAnimation(AppCores.verde),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      if (tarefas.isEmpty)
        _vazio('Nenhuma tarefa neste dia.')
      else
        ...tarefas.map(
          (t) => CartaoTarefa(tarefa: t, aoTocar: () => abrirDetalhes(t)),
        ),
    ];
  }

  List<Widget> _conteudoSemana() {
    final inicio = primeiroDiaDaSemana(diaSelecionado);
    final dias = List.generate(7, (i) => inicio.add(Duration(days: i)));

    final widgets = <Widget>[
      SizedBox(
        height: 60,
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: _chipSemana(
                escolhido: semanaToda,
                aoTocar: () => setState(() => semanaToda = true),
                conteudo: (cor) => [
                  Icon(Icons.view_week_outlined, size: 16, color: cor),
                  const SizedBox(height: 3),
                  Text(
                    'Todos',
                    style: TextStyle(
                      color: cor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            for (final dia in dias) ...[
              const SizedBox(width: 6),
              Expanded(
                flex: 4,
                child: _chipDia(dia),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
    ];

    if (semanaToda) {
      widgets.addAll(
        _agrupadoPorDia(dias, vazio: 'Nenhuma tarefa nesta semana.'),
      );
      return widgets;
    }

    final doDia =
        tarefas.where((t) => mesmoDia(t.inicio, diaSelecionado)).toList();

    widgets.add(
      TituloSecao(
        texto: '${nomeDiaSemana(diaSelecionado)}, ${diaSelecionado.day}',
      ),
    );
    if (doDia.isEmpty) {
      widgets.add(_vazio('Nenhuma tarefa neste dia.'));
    } else {
      widgets.addAll(
        doDia.map(
          (t) => CartaoTarefa(tarefa: t, aoTocar: () => abrirDetalhes(t)),
        ),
      );
    }
    return widgets;
  }

  Widget _chipDia(DateTime dia) {
    final escolhido = !semanaToda && mesmoDia(dia, diaSelecionado);
    final temTarefa = tarefas.any((t) => mesmoDia(t.inicio, dia));

    return _chipSemana(
      escolhido: escolhido,
      aoTocar: () {
        setState(() {
          diaSelecionado = dia;
          semanaToda = false;
        });
      },
      conteudo: (cor) => [
        Text(
          letraDiaSemana(dia),
          style: TextStyle(
            color: escolhido ? cor : AppCores.textoSuave,
            fontSize: 11,
          ),
        ),
        Text(
          '${dia.day}',
          style: TextStyle(
            color: cor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        // Pontinho nos dias que têm tarefa.
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: temTarefa
                ? (escolhido ? Colors.white : AppCores.destaque)
                : Colors.transparent,
          ),
        ),
      ],
    );
  }

  Widget _chipSemana({
    required bool escolhido,
    required VoidCallback aoTocar,
    required List<Widget> Function(Color cor) conteudo,
  }) {
    final cor = escolhido ? Colors.white : AppCores.texto;

    return InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: escolhido ? AppCores.azul : AppCores.campo,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: escolhido ? AppCores.azul : AppCores.borda,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: conteudo(cor),
        ),
      ),
    );
  }

  List<Widget> _conteudoPeriodo() {
    if (inicioPeriodo == null || fimPeriodo == null) return [];

    final total = fimPeriodo!.difference(inicioPeriodo!).inDays + 1;
    final dias = List.generate(
      total,
      (i) => inicioPeriodo!.add(Duration(days: i)),
    );

    return _agrupadoPorDia(dias);
  }

  List<Widget> _agrupadoPorDia(
    List<DateTime> dias, {
    String vazio = 'Nenhuma tarefa no período.',
  }) {
    final widgets = <Widget>[];

    for (final dia in dias) {
      final doDia = tarefas.where((t) => mesmoDia(t.inicio, dia)).toList();
      if (doDia.isEmpty) continue;

      widgets.add(
        TituloSecao(texto: '${nomeDiaSemana(dia)}, ${dia.day}'),
      );
      widgets.addAll(
        doDia.map(
          (t) => CartaoTarefa(tarefa: t, aoTocar: () => abrirDetalhes(t)),
        ),
      );
    }

    if (widgets.isEmpty) widgets.add(_vazio(vazio));
    return widgets;
  }

  List<Widget> _conteudoMes() {
    final doDia = tarefas.where((t) => mesmoDia(t.inicio, diaSelecionado));

    return [
      CalendarioMes(
        mes: mesVisivel,
        selecionado: diaSelecionado,
        diasComTarefa: diasComTarefa,
        aoEscolherDia: (dia) {
          setState(() => diaSelecionado = dia);
        },
        aoVoltarMes: () {
          setState(() {
            mesVisivel = DateTime(mesVisivel.year, mesVisivel.month - 1);
          });
          carregar();
        },
        aoAvancarMes: () {
          setState(() {
            mesVisivel = DateTime(mesVisivel.year, mesVisivel.month + 1);
          });
          carregar();
        },
      ),
      const SizedBox(height: 16),
      TituloSecao(
        texto: mesmoDia(diaSelecionado, DateTime.now())
            ? 'Hoje · ${diaEMes(diaSelecionado)}'
            : diaEMes(diaSelecionado),
      ),
      if (doDia.isEmpty)
        _vazio('Nenhuma tarefa neste dia.')
      else
        ...doDia.map(
          (t) => CartaoTarefa(tarefa: t, aoTocar: () => abrirDetalhes(t)),
        ),
    ];
  }

  Widget _vazio(String texto) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Text(
          texto,
          style: const TextStyle(color: AppCores.textoSuave, fontSize: 13),
        ),
      ),
    );
  }

  Widget _botaoAdicionar() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: abrirNovaTarefa,
        icon: const Icon(Icons.add, size: 20),
        label: const Text(
          'Adicionar tarefa',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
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
    );
  }
}
