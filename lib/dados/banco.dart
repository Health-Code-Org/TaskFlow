import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'senha.dart';

class Banco {
  static Database? _conexao;

  static Future<Database> abrir() async {
    if (_conexao != null) return _conexao!;

    final caminho = join(await getDatabasesPath(), 'taskflow.db');

    _conexao = await openDatabase(
      caminho,
      version: 2,
      onCreate: criarTabelas,
      onUpgrade: atualizarTabelas,
    );

    return _conexao!;
  }

  static Future<void> atualizarTabelas(
    Database db,
    int versaoAntiga,
    int versaoNova,
  ) async {
    if (versaoAntiga < 2) {
      // A versão 1 não separava as tarefas por usuário. As tarefas que já
      // existiam passam a pertencer à conta de demonstração.
      await db.execute(
        'ALTER TABLE tarefas ADD COLUMN usuario_id INTEGER REFERENCES usuarios(id)',
      );
      await db.execute('''
        UPDATE tarefas SET usuario_id = COALESCE(
          (SELECT id FROM usuarios WHERE email = 'aluno@fmu.br'),
          (SELECT MIN(id) FROM usuarios)
        )
      ''');
    }
  }

  static Future<void> criarTabelas(Database db, int versao) async {
    await db.execute('''
      CREATE TABLE usuarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        senha TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tarefas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        inicio TEXT NOT NULL,
        fim TEXT,
        local TEXT,
        categoria TEXT,
        prioridade TEXT,
        lembrete INTEGER NOT NULL DEFAULT 0,
        concluida INTEGER NOT NULL DEFAULT 0,
        usuario_id INTEGER REFERENCES usuarios(id)
      )
    ''');

    await inserirDadosIniciais(db);
  }

  static Future<void> inserirDadosIniciais(Database db) async {
    final idAluno = await db.insert('usuarios', {
      'nome': 'Aluno FMU',
      'email': 'aluno@fmu.br',
      'senha': gerarHash('123456'),
    });

    final agora = DateTime.now();
    final hoje = DateTime(agora.year, agora.month, agora.day);

    DateTime emDias(int dias, int hora, int minuto) {
      return hoje.add(Duration(days: dias, hours: hora, minutes: minuto));
    }

    final exemplos = [
      {
        'titulo': 'Corrida no parque',
        'inicio': emDias(0, 6, 30),
        'fim': emDias(0, 7, 15),
        'local': 'Parque do Ibirapuera',
        'categoria': 'Pessoal',
        'prioridade': 'Baixa',
        'lembrete': 0,
        'concluida': 1,
      },
      {
        'titulo': 'Revisar e-mails',
        'inicio': emDias(0, 8, 0),
        'fim': emDias(0, 8, 30),
        'local': '',
        'categoria': 'Trabalho',
        'prioridade': 'Média',
        'lembrete': 0,
        'concluida': 1,
      },
      {
        'titulo': 'Revisão do planejamento Q4',
        'inicio': emDias(0, 9, 30),
        'fim': emDias(0, 10, 15),
        'local': 'Sala Atlas',
        'categoria': 'Trabalho',
        'prioridade': 'Alta',
        'lembrete': 1,
        'concluida': 0,
      },
      {
        'titulo': 'Almoço com Júlia',
        'inicio': emDias(0, 12, 30),
        'fim': emDias(0, 13, 30),
        'local': 'Bistrô Central',
        'categoria': 'Pessoal',
        'prioridade': 'Média',
        'lembrete': 0,
        'concluida': 0,
      },
      {
        'titulo': 'Consulta com Dra. Ana',
        'inicio': emDias(0, 14, 0),
        'fim': emDias(0, 15, 0),
        'local': 'Clínica Aurora',
        'categoria': 'Saúde',
        'prioridade': 'Alta',
        'lembrete': 1,
        'concluida': 0,
      },
      {
        'titulo': 'Comprar mantimentos',
        'inicio': emDias(0, 18, 30),
        'fim': emDias(0, 19, 15),
        'local': '',
        'categoria': 'Pessoal',
        'prioridade': 'Baixa',
        'lembrete': 0,
        'concluida': 0,
      },
      {
        'titulo': 'Planejar a semana',
        'inicio': emDias(0, 20, 0),
        'fim': emDias(0, 20, 20),
        'local': '',
        'categoria': 'Rotina',
        'prioridade': 'Média',
        'lembrete': 0,
        'concluida': 0,
      },
      {
        'titulo': 'Enviar relatório semanal',
        'inicio': emDias(-1, 17, 30),
        'fim': emDias(-1, 18, 0),
        'local': '',
        'categoria': 'Trabalho',
        'prioridade': 'Alta',
        'lembrete': 0,
        'concluida': 0,
      },
      {
        'titulo': 'Renovar assinatura do software',
        'inicio': emDias(-1, 18, 0),
        'fim': emDias(-1, 18, 15),
        'local': '',
        'categoria': 'Trabalho',
        'prioridade': 'Média',
        'lembrete': 1,
        'concluida': 1,
      },
      {
        'titulo': 'Agendar revisão do carro',
        'inicio': emDias(-3, 9, 0),
        'fim': emDias(-3, 9, 30),
        'local': '',
        'categoria': 'Pessoal',
        'prioridade': 'Média',
        'lembrete': 0,
        'concluida': 0,
      },
      {
        'titulo': 'Apresentação do projeto',
        'inicio': emDias(1, 10, 0),
        'fim': emDias(1, 11, 0),
        'local': 'Meet',
        'categoria': 'Trabalho',
        'prioridade': 'Alta',
        'lembrete': 1,
        'concluida': 0,
      },
      {
        'titulo': 'Revisar orçamento',
        'inicio': emDias(1, 15, 0),
        'fim': emDias(1, 16, 0),
        'local': '',
        'categoria': 'Trabalho',
        'prioridade': 'Média',
        'lembrete': 0,
        'concluida': 0,
      },
      {
        'titulo': 'Dentista',
        'inicio': emDias(5, 9, 0),
        'fim': emDias(5, 9, 45),
        'local': 'Clínica Sorriso',
        'categoria': 'Saúde',
        'prioridade': 'Média',
        'lembrete': 1,
        'concluida': 0,
      },
      {
        'titulo': 'Reunião de alinhamento',
        'inicio': emDias(2, 11, 0),
        'fim': emDias(2, 12, 0),
        'local': 'Sala Atlas',
        'categoria': 'Trabalho',
        'prioridade': 'Média',
        'lembrete': 0,
        'concluida': 0,
      },
    ];

    for (final exemplo in exemplos) {
      await db.insert('tarefas', {
        'titulo': exemplo['titulo'],
        'inicio': (exemplo['inicio'] as DateTime).toIso8601String(),
        'fim': (exemplo['fim'] as DateTime).toIso8601String(),
        'local': exemplo['local'],
        'categoria': exemplo['categoria'],
        'prioridade': exemplo['prioridade'],
        'lembrete': exemplo['lembrete'],
        'concluida': exemplo['concluida'],
        'usuario_id': idAluno,
      });
    }
  }
}
