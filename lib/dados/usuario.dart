class Usuario {
  final int? id;
  final String nome;
  final String email;
  final String senha;

  Usuario({
    this.id,
    required this.nome,
    required this.email,
    required this.senha,
  });

  Map<String, Object?> paraMapa() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'senha': senha,
    };
  }

  factory Usuario.doMapa(Map<String, Object?> mapa) {
    return Usuario(
      id: mapa['id'] as int?,
      nome: mapa['nome'] as String,
      email: mapa['email'] as String,
      senha: mapa['senha'] as String,
    );
  }
}
