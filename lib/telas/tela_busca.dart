import 'package:flutter/material.dart';

import '../app_cores.dart';
import '../dados/tarefa.dart';
import '../dados/tarefa_dao.dart';
import '../widgets/cartao_tarefa.dart';
import 'tela_detalhes.dart';

class TelaBusca extends StatefulWidget {
  const TelaBusca({super.key});

  @override
  State<TelaBusca> createState() => _TelaBuscaState();
}

class _TelaBuscaState extends State<TelaBusca> {
  final dao = TarefaDao();
  final controller = TextEditingController();

  List<Tarefa> todas = [];
  String termo = '';

  @override
  void initState() {
    super.initState();
    carregar();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> carregar() async {
    final lista = await dao.listarTodas();
    if (!mounted) return;
    setState(() => todas = lista);
  }

  Future<void> abrir(Tarefa tarefa) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => TelaDetalhes(tarefa: tarefa)),
    );
    await carregar();
  }

  @override
  Widget build(BuildContext context) {
    final busca = termo.trim().toLowerCase();
    final resultados = busca.isEmpty
        ? <Tarefa>[]
        : todas
            .where((t) =>
                t.titulo.toLowerCase().contains(busca) ||
                t.local.toLowerCase().contains(busca) ||
                t.categoria.toLowerCase().contains(busca))
            .toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 20, 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back),
                    color: AppCores.texto,
                  ),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      autofocus: true,
                      style: const TextStyle(color: AppCores.texto),
                      onChanged: (valor) => setState(() => termo = valor),
                      decoration: InputDecoration(
                        hintText: 'Buscar tarefa, local ou categoria',
                        hintStyle: const TextStyle(
                          color: AppCores.textoSuave,
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: AppCores.campo,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppCores.borda),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppCores.destaque),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  if (busca.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 60),
                      child: Center(
                        child: Text(
                          'Digite para buscar na sua agenda.',
                          style: TextStyle(
                            color: AppCores.textoSuave,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    )
                  else if (resultados.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 60),
                      child: Center(
                        child: Text(
                          'Nenhuma tarefa encontrada.',
                          style: TextStyle(
                            color: AppCores.textoSuave,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    )
                  else ...[
                    TituloSecao(
                      texto: '${resultados.length} resultado(s)',
                    ),
                    ...resultados.map(
                      (t) => CartaoTarefa(tarefa: t, aoTocar: () => abrir(t)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
