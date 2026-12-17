
class SessaoChamada {
  final String id;
  final String disciplina;
  final String professorNome;
  final DateTime dataHoraInicio;
  final DateTime? dataHoraFim;
  final bool ativa;
  final String? codigoAcesso;

  SessaoChamada({
    required this.id,
    required this.disciplina,
    required this.professorNome,
    required this.dataHoraInicio,
    this.dataHoraFim,
    required this.ativa,
    this.codigoAcesso,
  });

  factory SessaoChamada.fromJson(Map<String, dynamic> json) {
    return SessaoChamada(
      id: json['id'].toString(),
      disciplina:
          json['nomeDisciplina']?.toString() ?? 'Disciplina',
      professorNome:
          json['nomeProfessor']?.toString() ?? 'Professor',
      dataHoraInicio: DateTime.parse(
        json['dataHoraInicio'].toString(),
      ),
      dataHoraFim: json['dataHoraFim'] != null
          ? DateTime.parse(json['dataHoraFim'].toString())
          : null,
      ativa: json['ativa'] == true,
      codigoAcesso: json['codigoAcesso']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomeDisciplina': disciplina,
      'nomeProfessor': professorNome,
      'dataHoraInicio': dataHoraInicio.toIso8601String(),
      'dataHoraFim': dataHoraFim?.toIso8601String(),
      'ativa': ativa,
      'codigoAcesso': codigoAcesso,
    };
  }
}
