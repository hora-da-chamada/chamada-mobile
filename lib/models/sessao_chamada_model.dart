class SessaoChamada {
  final String id;
  final String disciplina;
  final String professorNome;
  final DateTime dataHoraInicio;
  final bool ativa;
  final String? codigoAcesso;

  SessaoChamada({
    required this.id,
    required this.disciplina,
    required this.professorNome,
    required this.dataHoraInicio,
    required this.ativa,
    this.codigoAcesso,
  });

  factory SessaoChamada.fromJson(Map<String, dynamic> json) {
    return SessaoChamada(
      id: json['id'],
      disciplina: json['nomeDisciplina'] ?? 'Disciplina',
      professorNome: json['nomeProfessor'] ?? 'Professor',
      dataHoraInicio: DateTime.parse(json['dataHoraInicio']),
      ativa: json['ativa'] ?? true,
      codigoAcesso: json['codigoAcesso'],
    );
  }
}