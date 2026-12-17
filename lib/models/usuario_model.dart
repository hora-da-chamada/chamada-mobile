
class Usuario {
  final String? id;
  final String nome;
  final String email;
  final String matricula;
  final String tipo;
  final String? token;

  Usuario({
    this.id,
    required this.nome,
    required this.email,
    required this.matricula,
    required this.tipo,
    this.token,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id']?.toString(),
      nome: json['nome']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      matricula: json['matricula']?.toString() ?? '',
      tipo: json['tipo']?.toString() ?? 'ALUNO',
      token: json['token']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'matricula': matricula,
      'tipo': tipo,
      'token': token,
    };
  }

  Usuario comToken(String novoToken) {
    return Usuario(
      id: id,
      nome: nome,
      email: email,
      matricula: matricula,
      tipo: tipo,
      token: novoToken,
    );
  }
}
