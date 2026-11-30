import 'usuario.dart';

/// Guarda quem está logado enquanto o app está aberto.
class Sessao {
  static Usuario? usuario;

  static int get idUsuario {
    final id = usuario?.id;
    if (id == null) {
      throw StateError('Nenhum usuário logado.');
    }
    return id;
  }

  static void encerrar() {
    usuario = null;
  }
}
