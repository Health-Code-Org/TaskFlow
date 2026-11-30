import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/dados/tarefa.dart';
import 'package:taskflow/datas.dart';

void main() {
  final agora = DateTime.now();

  Tarefa criar({
    required Duration deslocamentoInicio,
    required Duration deslocamentoFim,
    bool concluida = false,
  }) {
    return Tarefa(
      titulo: 'Tarefa de teste',
      inicio: agora.add(deslocamentoInicio),
      fim: agora.add(deslocamentoFim),
      concluida: concluida,
    );
  }

  group('situacao da tarefa', () {
    test('tarefa marcada como concluida', () {
      final tarefa = criar(
        deslocamentoInicio: const Duration(hours: -3),
        deslocamentoFim: const Duration(hours: -2),
        concluida: true,
      );

      expect(tarefa.situacao, 'concluida');
      expect(tarefa.descricaoSituacao, 'Concluída');
    });

    test('tarefa acontecendo agora fica em andamento', () {
      final tarefa = criar(
        deslocamentoInicio: const Duration(minutes: -10),
        deslocamentoFim: const Duration(minutes: 20),
      );

      expect(tarefa.situacao, 'andamento');
    });

    test('tarefa vencida e nao concluida fica atrasada', () {
      final tarefa = criar(
        deslocamentoInicio: const Duration(hours: -2),
        deslocamentoFim: const Duration(hours: -1),
      );

      expect(tarefa.situacao, 'atrasada');
      expect(tarefa.descricaoSituacao, contains('Atrasada'));
    });

    test('tarefa futura fica agendada', () {
      final tarefa = criar(
        deslocamentoInicio: const Duration(hours: 2),
        deslocamentoFim: const Duration(hours: 3),
      );

      expect(tarefa.situacao, 'agendada');
      expect(tarefa.descricaoSituacao, '');
    });
  });

  group('conversao para o banco', () {
    test('o mapa volta com os mesmos dados', () {
      final original = Tarefa(
        id: 7,
        titulo: 'Revisão do planejamento',
        inicio: DateTime(2026, 9, 14, 9, 30),
        fim: DateTime(2026, 9, 14, 10, 15),
        local: 'Sala Atlas',
        categoria: 'Trabalho',
        prioridade: 'Alta',
        lembrete: true,
        concluida: false,
      );

      final copia = Tarefa.doMapa(original.paraMapa());

      expect(copia.id, original.id);
      expect(copia.titulo, original.titulo);
      expect(copia.inicio, original.inicio);
      expect(copia.fim, original.fim);
      expect(copia.local, original.local);
      expect(copia.categoria, original.categoria);
      expect(copia.prioridade, original.prioridade);
      expect(copia.lembrete, isTrue);
      expect(copia.concluida, isFalse);
    });

    test('lembrete e concluida viram 1 e 0', () {
      final tarefa = Tarefa(
        titulo: 'Teste',
        inicio: DateTime(2026, 1, 1, 8),
        lembrete: true,
        concluida: true,
      );

      final mapa = tarefa.paraMapa();

      expect(mapa['lembrete'], 1);
      expect(mapa['concluida'], 1);
      expect(mapa['fim'], isNull);
    });
  });

  group('ajudantes de data', () {
    test('mesmoDia ignora a hora', () {
      expect(
        mesmoDia(DateTime(2026, 9, 14, 8), DateTime(2026, 9, 14, 23)),
        isTrue,
      );
      expect(
        mesmoDia(DateTime(2026, 9, 14), DateTime(2026, 9, 15)),
        isFalse,
      );
    });

    test('primeiroDiaDaSemana cai na segunda', () {
      final quarta = DateTime(2026, 9, 16);
      final segunda = primeiroDiaDaSemana(quarta);

      expect(segunda.weekday, DateTime.monday);
      expect(segunda.day, 14);
    });

    test('horaMinuto completa com zero', () {
      expect(horaMinuto(DateTime(2026, 1, 1, 9, 5)), '09:05');
    });

    test('duracaoEmTexto resume minutos, horas e dias', () {
      expect(duracaoEmTexto(const Duration(minutes: 30)), '30 min');
      expect(duracaoEmTexto(const Duration(hours: 16)), '16 h');
      expect(duracaoEmTexto(const Duration(days: 2)), '2 dias');
    });
  });
}
