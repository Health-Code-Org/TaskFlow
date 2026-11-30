import 'package:flutter/material.dart';

import '../app_cores.dart';
import '../dados/tarefa_dao.dart';
import '../datas.dart';
import '../widgets/calendario_mes.dart';

class TelaPeriodo extends StatefulWidget {
  final DateTime mesInicial;

  const TelaPeriodo({super.key, required this.mesInicial});

  @override
  State<TelaPeriodo> createState() => _TelaPeriodoState();
}

class _TelaPeriodoState extends State<TelaPeriodo> {
  final dao = TarefaDao();

  late DateTime mesVisivel;
  DateTime? inicio;
  DateTime? fim;
  List<DateTime> diasComTarefa = [];

  @override
  void initState() {
    super.initState();
    mesVisivel = widget.mesInicial;
    carregarDias();
  }

  Future<void> carregarDias() async {
    final dias = await dao.diasComTarefa(mesVisivel);
    if (!mounted) return;
    setState(() => diasComTarefa = dias);
  }

  void escolher(DateTime dia) {
    setState(() {
      if (inicio == null || fim != null) {
        inicio = dia;
        fim = null;
      } else if (dia.isBefore(inicio!)) {
        fim = inicio;
        inicio = dia;
      } else {
        fim = dia;
      }
    });
  }

  int get totalDeDias {
    if (inicio == null || fim == null) return 0;
    return fim!.difference(inicio!).inDays + 1;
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
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selecionar período',
                        style: TextStyle(
                          color: AppCores.texto,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Toque no primeiro e no último dia',
                        style: TextStyle(
                          color: AppCores.textoSuave,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppCores.campo,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppCores.borda),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 15,
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 17,
                    color: AppCores.textoSuave,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Personalizado',
                    style: TextStyle(color: AppCores.texto, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CalendarioMes(
              mes: mesVisivel,
              diasComTarefa: diasComTarefa,
              inicioIntervalo: inicio,
              fimIntervalo: fim,
              selecionado: fim == null ? inicio : null,
              aoEscolherDia: escolher,
              aoVoltarMes: () {
                setState(() {
                  mesVisivel = DateTime(mesVisivel.year, mesVisivel.month - 1);
                });
                carregarDias();
              },
              aoAvancarMes: () {
                setState(() {
                  mesVisivel = DateTime(mesVisivel.year, mesVisivel.month + 1);
                });
                carregarDias();
              },
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppCores.campo,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppCores.borda),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              child: Row(
                children: [
                  _ponta('INÍCIO', inicio),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(
                      Icons.arrow_forward,
                      size: 16,
                      color: AppCores.textoSuave,
                    ),
                  ),
                  _ponta('FIM', fim),
                  Text(
                    totalDeDias == 0
                        ? '—'
                        : totalDeDias == 1
                            ? '1 dia'
                            : '$totalDeDias dias',
                    style: const TextStyle(
                      color: AppCores.textoSuave,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: inicio == null || fim == null
                    ? null
                    : () => Navigator.of(context).pop([inicio!, fim!]),
                icon: const Icon(Icons.check, size: 20),
                label: const Text(
                  'Confirmar período',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppCores.destaque,
                  foregroundColor: AppCores.fundo,
                  disabledBackgroundColor: AppCores.borda,
                  disabledForegroundColor: AppCores.textoSuave,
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

  Widget _ponta(String rotulo, DateTime? valor) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rotulo,
            style: const TextStyle(
              color: AppCores.textoSuave,
              fontSize: 10,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            valor == null ? '—' : diaEMes(valor),
            style: const TextStyle(color: AppCores.texto, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
