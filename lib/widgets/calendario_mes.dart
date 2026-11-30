import 'package:flutter/material.dart';

import '../app_cores.dart';
import '../datas.dart';

class CalendarioMes extends StatelessWidget {
  final DateTime mes;
  final DateTime? selecionado;
  final DateTime? inicioIntervalo;
  final DateTime? fimIntervalo;
  final List<DateTime> diasComTarefa;
  final void Function(DateTime dia) aoEscolherDia;
  final VoidCallback? aoVoltarMes;
  final VoidCallback? aoAvancarMes;

  const CalendarioMes({
    super.key,
    required this.mes,
    required this.diasComTarefa,
    required this.aoEscolherDia,
    this.selecionado,
    this.inicioIntervalo,
    this.fimIntervalo,
    this.aoVoltarMes,
    this.aoAvancarMes,
  });

  bool _dentroDoIntervalo(DateTime dia) {
    if (inicioIntervalo == null || fimIntervalo == null) return false;
    return !dia.isBefore(inicioIntervalo!) && !dia.isAfter(fimIntervalo!);
  }

  bool _pontaDoIntervalo(DateTime dia) {
    return (inicioIntervalo != null && mesmoDia(dia, inicioIntervalo!)) ||
        (fimIntervalo != null && mesmoDia(dia, fimIntervalo!));
  }

  @override
  Widget build(BuildContext context) {
    final primeiro = DateTime(mes.year, mes.month, 1);
    final diasNoMes = DateTime(mes.year, mes.month + 1, 0).day;
    final vazios = primeiro.weekday % 7;

    final celulas = <Widget>[];
    for (var i = 0; i < vazios; i++) {
      celulas.add(const SizedBox());
    }
    for (var dia = 1; dia <= diasNoMes; dia++) {
      celulas.add(_celula(DateTime(mes.year, mes.month, dia)));
    }

    return Container(
      decoration: BoxDecoration(
        color: AppCores.campo,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppCores.borda),
      ),
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: aoVoltarMes,
                icon: const Icon(Icons.chevron_left, size: 20),
                color: AppCores.textoSuave,
                visualDensity: VisualDensity.compact,
              ),
              Expanded(
                child: Text(
                  nomeMes(mes).toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppCores.texto,
                    fontSize: 12,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                onPressed: aoAvancarMes,
                icon: const Icon(Icons.chevron_right, size: 20),
                color: AppCores.textoSuave,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: letrasSemana
                .map(
                  (letra) => Expanded(
                    child: Text(
                      letra,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppCores.textoSuave,
                        fontSize: 11,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1,
            children: celulas,
          ),
        ],
      ),
    );
  }

  Widget _celula(DateTime dia) {
    final hoje = mesmoDia(dia, DateTime.now());
    final escolhido = selecionado != null && mesmoDia(dia, selecionado!);
    final noIntervalo = _dentroDoIntervalo(dia);
    final ponta = _pontaDoIntervalo(dia);
    final temTarefa = diasComTarefa.any((d) => mesmoDia(d, dia));

    Color fundo = Colors.transparent;
    if (ponta || escolhido) {
      fundo = AppCores.azul;
    } else if (noIntervalo) {
      fundo = AppCores.azul.withValues(alpha: 0.25);
    } else if (hoje) {
      fundo = AppCores.borda;
    }

    return InkWell(
      onTap: () => aoEscolherDia(dia),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${dia.day}',
              style: TextStyle(
                color: (ponta || escolhido) ? Colors.white : AppCores.texto,
                fontSize: 13,
                fontWeight: (ponta || escolhido || hoje)
                    ? FontWeight.w700
                    : FontWeight.w400,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: temTarefa ? AppCores.destaque : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
