import '../datas.dart';

class Tarefa {
  final int? id;
  final String titulo;
  final DateTime inicio;
  final DateTime? fim;
  final String local;
  final String categoria;
  final String prioridade;
  final bool lembrete;
  final bool concluida;

  Tarefa({
    this.id,
    required this.titulo,
    required this.inicio,
    this.fim,
    this.local = '',
    this.categoria = 'Pessoal',
    this.prioridade = 'Média',
    this.lembrete = false,
    this.concluida = false,
  });

  Tarefa copiarCom({
    int? id,
    String? titulo,
    DateTime? inicio,
    DateTime? fim,
    String? local,
    String? categoria,
    String? prioridade,
    bool? lembrete,
    bool? concluida,
  }) {
    return Tarefa(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      inicio: inicio ?? this.inicio,
      fim: fim ?? this.fim,
      local: local ?? this.local,
      categoria: categoria ?? this.categoria,
      prioridade: prioridade ?? this.prioridade,
      lembrete: lembrete ?? this.lembrete,
      concluida: concluida ?? this.concluida,
    );
  }

  Map<String, Object?> paraMapa() {
    return {
      'id': id,
      'titulo': titulo,
      'inicio': inicio.toIso8601String(),
      'fim': fim?.toIso8601String(),
      'local': local,
      'categoria': categoria,
      'prioridade': prioridade,
      'lembrete': lembrete ? 1 : 0,
      'concluida': concluida ? 1 : 0,
    };
  }

  factory Tarefa.doMapa(Map<String, Object?> mapa) {
    final fim = mapa['fim'] as String?;

    return Tarefa(
      id: mapa['id'] as int?,
      titulo: mapa['titulo'] as String,
      inicio: DateTime.parse(mapa['inicio'] as String),
      fim: fim == null ? null : DateTime.parse(fim),
      local: (mapa['local'] as String?) ?? '',
      categoria: (mapa['categoria'] as String?) ?? 'Pessoal',
      prioridade: (mapa['prioridade'] as String?) ?? 'Média',
      lembrete: (mapa['lembrete'] as int?) == 1,
      concluida: (mapa['concluida'] as int?) == 1,
    );
  }

  DateTime get termino => fim ?? inicio;

  String get situacao {
    if (concluida) return 'concluida';

    final agora = DateTime.now();
    if (agora.isAfter(inicio) && agora.isBefore(termino)) return 'andamento';
    if (termino.isBefore(agora)) return 'atrasada';
    return 'agendada';
  }

  Duration get atraso => DateTime.now().difference(termino);

  String get descricaoSituacao {
    switch (situacao) {
      case 'concluida':
        return 'Concluída';
      case 'andamento':
        return 'Em andamento';
      case 'atrasada':
        return 'Atrasada há ${duracaoEmTexto(atraso)}';
      default:
        return '';
    }
  }

  String get linhaResumo {
    final partes = <String>[horaMinuto(inicio)];

    final situacaoTexto = descricaoSituacao;
    if (situacaoTexto.isNotEmpty) partes.add(situacaoTexto);
    if (local.isNotEmpty) partes.add(local);
    if (partes.length == 1) partes.add(categoria);

    return partes.join(' · ');
  }
}
