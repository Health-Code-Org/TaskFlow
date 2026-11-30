import 'banco.dart';
import 'sessao.dart';
import 'tarefa.dart';

/// Todas as operações ficam restritas às tarefas do usuário logado.
class TarefaDao {
  static const _doUsuario = 'usuario_id = ?';

  Future<int> inserir(Tarefa tarefa) async {
    final db = await Banco.abrir();
    final dados = tarefa.paraMapa()..remove('id');
    dados['usuario_id'] = Sessao.idUsuario;
    return db.insert('tarefas', dados);
  }

  Future<void> atualizar(Tarefa tarefa) async {
    final db = await Banco.abrir();
    await db.update(
      'tarefas',
      tarefa.paraMapa(),
      where: 'id = ? AND $_doUsuario',
      whereArgs: [tarefa.id, Sessao.idUsuario],
    );
  }

  Future<void> remover(int id) async {
    final db = await Banco.abrir();
    await db.delete(
      'tarefas',
      where: 'id = ? AND $_doUsuario',
      whereArgs: [id, Sessao.idUsuario],
    );
  }

  Future<void> marcarConcluida(int id, bool concluida) async {
    final db = await Banco.abrir();
    await db.update(
      'tarefas',
      {'concluida': concluida ? 1 : 0},
      where: 'id = ? AND $_doUsuario',
      whereArgs: [id, Sessao.idUsuario],
    );
  }

  Future<List<Tarefa>> listarTodas() async {
    final db = await Banco.abrir();
    final linhas = await db.query(
      'tarefas',
      where: _doUsuario,
      whereArgs: [Sessao.idUsuario],
      orderBy: 'inicio',
    );
    return linhas.map(Tarefa.doMapa).toList();
  }

  Future<List<Tarefa>> listarPorIntervalo(DateTime inicio, DateTime fim) async {
    final db = await Banco.abrir();
    final linhas = await db.query(
      'tarefas',
      where: '$_doUsuario AND inicio >= ? AND inicio < ?',
      whereArgs: [
        Sessao.idUsuario,
        inicio.toIso8601String(),
        fim.toIso8601String(),
      ],
      orderBy: 'inicio',
    );
    return linhas.map(Tarefa.doMapa).toList();
  }

  Future<List<Tarefa>> listarPorDia(DateTime dia) async {
    final inicio = DateTime(dia.year, dia.month, dia.day);
    return listarPorIntervalo(inicio, inicio.add(const Duration(days: 1)));
  }

  Future<List<Tarefa>> listarPorMes(DateTime mes) async {
    final inicio = DateTime(mes.year, mes.month, 1);
    final fim = DateTime(mes.year, mes.month + 1, 1);
    return listarPorIntervalo(inicio, fim);
  }

  Future<List<Tarefa>> listarComLembrete() async {
    final db = await Banco.abrir();
    final linhas = await db.query(
      'tarefas',
      where: '$_doUsuario AND lembrete = 1',
      whereArgs: [Sessao.idUsuario],
      orderBy: 'inicio',
    );
    return linhas.map(Tarefa.doMapa).toList();
  }

  /// Pendentes são as tarefas não concluídas que começam até o fim de hoje:
  /// as atrasadas e as de hoje.
  Future<List<Tarefa>> listarPendentes() async {
    final db = await Banco.abrir();
    final agora = DateTime.now();
    final inicioDeAmanha = DateTime(agora.year, agora.month, agora.day + 1);
    final linhas = await db.query(
      'tarefas',
      where: '$_doUsuario AND concluida = 0 AND inicio < ?',
      whereArgs: [Sessao.idUsuario, inicioDeAmanha.toIso8601String()],
      orderBy: 'inicio',
    );
    return linhas.map(Tarefa.doMapa).toList();
  }

  Future<List<DateTime>> diasComTarefa(DateTime mes) async {
    final tarefas = await listarPorMes(mes);
    final dias = <DateTime>[];

    for (final tarefa in tarefas) {
      final dia = DateTime(
        tarefa.inicio.year,
        tarefa.inicio.month,
        tarefa.inicio.day,
      );
      if (!dias.contains(dia)) dias.add(dia);
    }

    return dias;
  }
}
