const _meses = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

const _mesesCurtos = [
  'jan',
  'fev',
  'mar',
  'abr',
  'mai',
  'jun',
  'jul',
  'ago',
  'set',
  'out',
  'nov',
  'dez',
];

const _diasSemana = [
  'Segunda',
  'Terça',
  'Quarta',
  'Quinta',
  'Sexta',
  'Sábado',
  'Domingo',
];

const letrasSemana = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

String nomeMes(DateTime data) => _meses[data.month - 1];

String nomeMesCurto(DateTime data) => _mesesCurtos[data.month - 1];

String nomeDiaSemana(DateTime data) => _diasSemana[data.weekday - 1];

String letraDiaSemana(DateTime data) => _diasSemana[data.weekday - 1][0];

String horaMinuto(DateTime data) {
  final hora = data.hour.toString().padLeft(2, '0');
  final minuto = data.minute.toString().padLeft(2, '0');
  return '$hora:$minuto';
}

String diaEMes(DateTime data) => '${data.day} ${nomeMesCurto(data)}';

bool mesmoDia(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

DateTime soData(DateTime data) => DateTime(data.year, data.month, data.day);

DateTime primeiroDiaDaSemana(DateTime data) {
  return soData(data).subtract(Duration(days: data.weekday - 1));
}

String duracaoEmTexto(Duration duracao) {
  final minutos = duracao.inMinutes.abs();
  if (minutos < 60) return '$minutos min';

  final horas = minutos ~/ 60;
  if (horas < 24) return '$horas h';

  final dias = horas ~/ 24;
  return dias == 1 ? '1 dia' : '$dias dias';
}
