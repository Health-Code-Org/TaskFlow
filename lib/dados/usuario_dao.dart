import 'banco.dart';
import 'senha.dart';
import 'usuario.dart';

class UsuarioDao {
  Future<Usuario?> autenticar(String email, String senha) async {
    final db = await Banco.abrir();

    final linhas = await db.query(
      'usuarios',
      where: 'email = ? AND senha = ?',
      whereArgs: [email.trim().toLowerCase(), gerarHash(senha)],
      limit: 1,
    );

    if (linhas.isEmpty) return null;
    return Usuario.doMapa(linhas.first);
  }

  Future<bool> emailJaUsado(String email) async {
    final db = await Banco.abrir();

    final linhas = await db.query(
      'usuarios',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    return linhas.isNotEmpty;
  }

  Future<int> cadastrar(String nome, String email, String senha) async {
    final db = await Banco.abrir();

    return db.insert('usuarios', {
      'nome': nome.trim(),
      'email': email.trim().toLowerCase(),
      'senha': gerarHash(senha),
    });
  }
}
