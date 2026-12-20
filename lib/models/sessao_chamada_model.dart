class SessaoChamada {
  final String id;
  final String nomeDisciplina;
  final String? professorId;
  final String nomeProfessor;
  final DateTime dataHoraInicio;
  final bool ativa;
  final String? codigoAcesso; 

  SessaoChamada({
    required this.id,
    required this.nomeDisciplina,
    this.professorId,
    required this.nomeProfessor,
    required this.dataHoraInicio,
    required this.ativa,
    this.codigoAcesso,
  });


  String get disciplina => nomeDisciplina;
  String get professorNome => nomeProfessor;

  factory SessaoChamada.fromJson(Map<String, dynamic> json) {
    return SessaoChamada(
      id: json['id'],
      nomeDisciplina: json['nomeDisciplina'] ?? 'Disciplina',
      professorId: json['professorId'],
      nomeProfessor: json['nomeProfessor'] ?? 'Professor',
      dataHoraInicio: DateTime.parse(json['dataHoraInicio']),
      ativa: json['ativa'] ?? true,
      codigoAcesso: json['codigoAcesso'],
    );
  }
}