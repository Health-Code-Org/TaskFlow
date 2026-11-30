import 'package:flutter/material.dart';

import '../app_cores.dart';
import '../dados/tarefa.dart';
import '../dados/tarefa_dao.dart';
import '../datas.dart';

class TelaNovaTarefa extends StatefulWidget {
  final DateTime dia;
  final Tarefa? tarefa;

  const TelaNovaTarefa({super.key, required this.dia, this.tarefa});

  @override
  State<TelaNovaTarefa> createState() => _TelaNovaTarefaState();
}

class _TelaNovaTarefaState extends State<TelaNovaTarefa> {
  final dao = TarefaDao();
  final tituloController = TextEditingController();
  final localController = TextEditingController();

  late DateTime data;
  TimeOfDay inicio = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay fim = const TimeOfDay(hour: 10, minute: 0);
  String categoria = 'Trabalho';
  String prioridade = 'Média';
  bool lembrete = false;
  bool salvando = false;

  static const categorias = [
    'Trabalho',
    'Pessoal',
    'Saúde',
    'Estudos',
    'Rotina',
  ];

  @override
  void initState() {
    super.initState();

    final tarefa = widget.tarefa;
    if (tarefa == null) {
      data = soData(widget.dia);
      return;
    }

    tituloController.text = tarefa.titulo;
    localController.text = tarefa.local;
    data = soData(tarefa.inicio);
    inicio = TimeOfDay.fromDateTime(tarefa.inicio);
    fim = TimeOfDay.fromDateTime(tarefa.termino);
    categoria = categorias.contains(tarefa.categoria)
        ? tarefa.categoria
        : categorias.first;
    prioridade = tarefa.prioridade;
    lembrete = tarefa.lembrete;
  }

  @override
  void dispose() {
    tituloController.dispose();
    localController.dispose();
    super.dispose();
  }

  DateTime juntar(TimeOfDay hora) {
    return DateTime(data.year, data.month, data.day, hora.hour, hora.minute);
  }

  Future<void> escolherData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: data,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (escolhida != null) setState(() => data = soData(escolhida));
  }

  Future<void> escolherHora(bool ehInicio) async {
    final escolhida = await showTimePicker(
      context: context,
      initialTime: ehInicio ? inicio : fim,
    );

    if (escolhida == null) return;

    setState(() {
      if (ehInicio) {
        inicio = escolhida;
        if (juntar(fim).isBefore(juntar(inicio))) {
          fim = TimeOfDay(
            hour: (escolhida.hour + 1) % 24,
            minute: escolhida.minute,
          );
        }
      } else {
        fim = escolhida;
      }
    });
  }

  Future<void> salvar() async {
    final titulo = tituloController.text.trim();

    if (titulo.isEmpty) {
      avisar('Dê um título para a tarefa.');
      return;
    }

    if (juntar(fim).isBefore(juntar(inicio))) {
      avisar('O horário de término é anterior ao de início.');
      return;
    }

    setState(() => salvando = true);

    final tarefa = Tarefa(
      id: widget.tarefa?.id,
      titulo: titulo,
      inicio: juntar(inicio),
      fim: juntar(fim),
      local: localController.text.trim(),
      categoria: categoria,
      prioridade: prioridade,
      lembrete: lembrete,
      concluida: widget.tarefa?.concluida ?? false,
    );

    if (widget.tarefa == null) {
      await dao.inserir(tarefa);
    } else {
      await dao.atualizar(tarefa);
    }

    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  void avisar(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.tarefa != null;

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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        editando ? 'Editar tarefa' : 'Nova tarefa',
                        style: const TextStyle(
                          color: AppCores.texto,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${nomeDiaSemana(data)}, ${data.day} de ${nomeMes(data)}',
                        style: const TextStyle(
                          color: AppCores.textoSuave,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  color: AppCores.textoSuave,
                ),
              ],
            ),
            const SizedBox(height: 14),
            _rotulo('Título'),
            TextField(
              controller: tituloController,
              style: const TextStyle(color: AppCores.texto),
              decoration: _decoracao('Ex.: Revisão do planejamento'),
            ),
            const SizedBox(height: 16),
            _rotulo('Data'),
            _campoToque(
              icone: Icons.calendar_month_outlined,
              texto: '${data.day} de ${nomeMes(data)} de ${data.year}',
              aoTocar: escolherData,
            ),
            const SizedBox(height: 16),
            _rotulo('Horário'),
            Row(
              children: [
                Expanded(
                  child: _campoToque(
                    icone: Icons.schedule,
                    texto: inicio.format(context),
                    aoTocar: () => escolherHora(true),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text('—', style: TextStyle(color: AppCores.textoSuave)),
                ),
                Expanded(
                  child: _campoToque(
                    icone: Icons.schedule,
                    texto: fim.format(context),
                    aoTocar: () => escolherHora(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _rotulo('Local'),
            TextField(
              controller: localController,
              style: const TextStyle(color: AppCores.texto),
              decoration: _decoracao(
                'Ex.: Sala Atlas',
                icone: Icons.place_outlined,
              ),
            ),
            const SizedBox(height: 16),
            _rotulo('Categoria'),
            Container(
              decoration: BoxDecoration(
                color: AppCores.campo,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppCores.borda),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: categoria,
                  isExpanded: true,
                  dropdownColor: AppCores.campo,
                  icon: const Icon(
                    Icons.expand_more,
                    color: AppCores.textoSuave,
                  ),
                  style: const TextStyle(
                    color: AppCores.texto,
                    fontSize: 14,
                  ),
                  items: categorias
                      .map(
                        (c) => DropdownMenuItem(value: c, child: Text(c)),
                      )
                      .toList(),
                  onChanged: (valor) {
                    if (valor != null) setState(() => categoria = valor);
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            _rotulo('Prioridade'),
            Row(
              children: ['Baixa', 'Média', 'Alta'].map((nivel) {
                final escolhido = prioridade == nivel;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => setState(() => prioridade = nivel),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: escolhido ? AppCores.laranja : AppCores.campo,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color:
                                escolhido ? AppCores.laranja : AppCores.borda,
                          ),
                        ),
                        child: Text(
                          nivel,
                          style: TextStyle(
                            color:
                                escolhido ? AppCores.fundo : AppCores.textoSuave,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            InkWell(
              onTap: () => setState(() => lembrete = !lembrete),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  color: AppCores.campo,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppCores.borda),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Lembrar 30 min antes',
                      style: TextStyle(color: AppCores.texto, fontSize: 14),
                    ),
                    Text(
                      lembrete ? 'ATIVO' : 'INATIVO',
                      style: TextStyle(
                        color: lembrete ? AppCores.verde : AppCores.textoSuave,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: salvando ? null : salvar,
                icon: const Icon(Icons.check, size: 20),
                label: Text(
                  editando ? 'Salvar alterações' : 'Salvar tarefa',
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
          ],
        ),
      ),
    );
  }

  Widget _rotulo(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        texto,
        style: const TextStyle(color: AppCores.textoSuave, fontSize: 13),
      ),
    );
  }

  InputDecoration _decoracao(String dica, {IconData? icone}) {
    return InputDecoration(
      hintText: dica,
      hintStyle: const TextStyle(color: AppCores.textoSuave, fontSize: 14),
      prefixIcon:
          icone == null ? null : Icon(icone, color: AppCores.textoSuave, size: 20),
      filled: true,
      fillColor: AppCores.campo,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppCores.borda),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppCores.destaque),
      ),
    );
  }

  Widget _campoToque({
    required IconData icone,
    required String texto,
    required VoidCallback aoTocar,
  }) {
    return InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: AppCores.campo,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppCores.borda),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Icon(icone, color: AppCores.textoSuave, size: 19),
            const SizedBox(width: 12),
            Text(
              texto,
              style: const TextStyle(color: AppCores.texto, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
