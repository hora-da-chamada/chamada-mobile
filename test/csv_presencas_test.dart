import 'package:flutter_test/flutter_test.dart';
import 'package:chamada_ufam/core/export/csv_presencas.dart';
import 'package:chamada_ufam/models/presenca_model.dart';
import 'package:chamada_ufam/models/sessao_chamada_model.dart';

void main() {
  final sessao = SessaoChamada(
    id: '1',
    nomeDisciplina: 'Cálculo I',
    nomeProfessor: 'Maria',
    dataHoraInicio: DateTime(2026, 12, 26, 14, 30),
    ativa: false,
  );

  Presenca presenca(String nome, String matricula) => Presenca(
        id: 'x',
        nomeAluno: nome,
        matricula: matricula,
        dataHoraRegistro: DateTime(2026, 12, 26, 14, 35),
      );

  test('CSV tem cabeçalho, escapa aspas e vírgulas e protege fórmulas', () {
    final csv = gerarCsv(sessao, [
      presenca('Silva, João "Jota"', '2023001'),
      presenca('=SOMA(1;1)', '2023002'),
    ]);
    final linhas = csv.split('\r\n');

    expect(linhas.first, 'Disciplina;Data;Nome;Matrícula;Horário');
    expect(linhas[1],
        '"Cálculo I";"26/12/2026";"Silva, João ""Jota""";"2023001";14:35');
    expect(linhas[2], contains('"\'=SOMA(1;1)"'));
  });

  test('CSV sem presentes tem só o cabeçalho', () {
    expect(gerarCsv(sessao, []), 'Disciplina;Data;Nome;Matrícula;Horário');
  });

  test('nome do arquivo leva a disciplina sem acentos', () {
    expect(nomeArquivoCsv(sessao), 'presencas_calculo_i_2026-12-26_1430.csv');
  });
}