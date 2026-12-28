class Presenca {
  final String id;
  final String nomeAluno;
  final String matricula;
  final DateTime dataHoraRegistro;

  Presenca({
    required this.id,
    required this.nomeAluno,
    required this.matricula,
    required this.dataHoraRegistro,
  });

  factory Presenca.fromJson(Map<String, dynamic> json) {
    return Presenca(
      id: json['id'],
      nomeAluno: json['nomeAluno'] ?? 'Aluno',
      matricula: json['matriculaAluno'] ?? '',
      dataHoraRegistro: DateTime.parse(json['dataHoraRegistro']),
    );
  }
}