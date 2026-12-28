import 'dart:convert';
import 'package:share_plus/share_plus.dart';
import 'package:chamada_ufam/models/presenca_model.dart';
import 'package:chamada_ufam/models/sessao_chamada_model.dart';

String _doisDigitos(int n) => n.toString().padLeft(2, '0');
String _celula(String valor) {
  final seguro = valor.startsWith(RegExp(r'[=+\-@]')) ? "'$valor" : valor;
  return '"${seguro.replaceAll('"', '""')}"';
}

String _semAcentos(String texto) {
  const com = 'áàâãäéèêëíìîïóòôõöúùûüçñÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇÑ';
  const sem = 'aaaaaeeeeiiiiooooouuuucnAAAAAEEEEIIIIOOOOOUUUUCN';
  var resultado = texto;
  for (var i = 0; i < com.length; i++) {
    resultado = resultado.replaceAll(com[i], sem[i]);
  }
  return resultado;
}

String _data(DateTime d) =>
    '${_doisDigitos(d.day)}/${_doisDigitos(d.month)}/${d.year}';
String nomeArquivoCsv(SessaoChamada sessao) {
  final d = sessao.dataHoraInicio;
  var disciplina = _semAcentos(sessao.disciplina)
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  if (disciplina.length > 30) disciplina = disciplina.substring(0, 30);
  if (disciplina.isEmpty) disciplina = 'chamada';
  return 'presencas_${disciplina}_${d.year}-${_doisDigitos(d.month)}-'
      '${_doisDigitos(d.day)}_${_doisDigitos(d.hour)}${_doisDigitos(d.minute)}.csv';
}

/// Texto do CSV (separador ";", que o Excel em português abre em colunas).
String gerarCsv(SessaoChamada sessao, List<Presenca> presencas) {
  final data = _data(sessao.dataHoraInicio);
  final linhas = [
    'Disciplina;Data;Nome;Matrícula;Horário',
    for (final p in presencas)
      [
        _celula(sessao.disciplina),
        _celula(data),
        _celula(p.nomeAluno),
        _celula(p.matricula),
        '${_doisDigitos(p.dataHoraRegistro.hour)}:'
            '${_doisDigitos(p.dataHoraRegistro.minute)}',
      ].join(';'),
  ];
  return linhas.join('\r\n');
}

Future<void> exportarPresencas(
    SessaoChamada sessao, List<Presenca> presencas) async {
  final bytes = utf8.encode('\uFEFF${gerarCsv(sessao, presencas)}');

  await SharePlus.instance.share(ShareParams(
    files: [XFile.fromData(bytes, mimeType: 'text/csv')],
    fileNameOverrides: [nomeArquivoCsv(sessao)],
  ));
}