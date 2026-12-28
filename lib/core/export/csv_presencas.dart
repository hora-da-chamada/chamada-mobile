import 'dart:convert';
import 'package:share_plus/share_plus.dart';
import 'package:chamada_ufam/models/presenca_model.dart';
import 'package:chamada_ufam/models/sessao_chamada_model.dart';

String _doisDigitos(int n) => n.toString().padLeft(2, '0');

String _celula(String valor) {
  final seguro = valor.startsWith(RegExp(r'[=+\-@]')) ? "'$valor" : valor;
  return '"${seguro.replaceAll('"', '""')}"';
}

Future<void> exportarPresencas(
    SessaoChamada sessao, List<Presenca> presencas) async {
  final d = sessao.dataHoraInicio;
  final linhas = [
    'Nome;Matrícula;Horário',
    for (final p in presencas)
      [
        _celula(p.nomeAluno),
        _celula(p.matricula),
        '${_doisDigitos(p.dataHoraRegistro.hour)}:'
            '${_doisDigitos(p.dataHoraRegistro.minute)}',
      ].join(';'),
  ];

  final bytes = utf8.encode('\uFEFF${linhas.join('\r\n')}');
  final arquivo = 'presencas_${d.year}-${_doisDigitos(d.month)}-'
      '${_doisDigitos(d.day)}_${_doisDigitos(d.hour)}'
      '${_doisDigitos(d.minute)}.csv';

  await SharePlus.instance.share(ShareParams(
    files: [XFile.fromData(bytes, mimeType: 'text/csv')],
    fileNameOverrides: [arquivo],
  ));
}