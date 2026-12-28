import 'package:flutter/material.dart';
import 'package:chamada_ufam/core/network/api_exception.dart';
import 'package:chamada_ufam/models/presenca_model.dart';
import 'package:chamada_ufam/models/sessao_chamada_model.dart';
import 'package:chamada_ufam/services/sessao_chamada_service.dart';
import 'package:chamada_ufam/core/export/csv_presencas.dart';
String _doisDigitos(int n) => n.toString().padLeft(2, '0');
String _hora(DateTime d) => '${_doisDigitos(d.hour)}:${_doisDigitos(d.minute)}';
String _data(DateTime d) =>
    '${_doisDigitos(d.day)}/${_doisDigitos(d.month)}/${d.year}';

class HistoricoScreen extends StatelessWidget {
  final String? token;
  const HistoricoScreen({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return _ListaRemota<SessaoChamada>(
      titulo: 'Histórico de chamadas',
      vazio: 'Nenhuma chamada encerrada ainda.',
      carregar: () => SessaoChamadaService().listarHistorico(token),
      item: (context, s) => ListTile(
        title: Text(s.disciplina),
        subtitle: Text('${_data(s.dataHoraInicio)} às ${_hora(s.dataHoraInicio)}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => _ListaRemota<Presenca>(
              titulo: '${s.disciplina}, ${_data(s.dataHoraInicio)}',
              vazio: 'Nenhum aluno registrou presença.',
              carregar: () =>
                  SessaoChamadaService().listarPresencas(s.id, token),
              item: (_, p) => ListTile(
                leading: const Icon(Icons.person),
                title: Text(p.nomeAluno),
                subtitle: Text('Registrado às ${_hora(p.dataHoraRegistro)}'),
              ),
              aoExportar: (lista) => exportarPresencas(s, lista),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tela de lista com carregamento, erro, vazio e "puxar para atualizar".
class _ListaRemota<T> extends StatefulWidget {
  final String titulo;
  final String vazio;
  final Future<List<T>> Function() carregar;
  final Widget Function(BuildContext, T) item;
  final Future<void> Function(List<T>)? aoExportar;

  const _ListaRemota({
    required this.titulo,
    required this.vazio,
    required this.carregar,
    required this.item,
    this.aoExportar,
  });

  @override
  State<_ListaRemota<T>> createState() => _ListaRemotaState<T>();
}

class _ListaRemotaState<T> extends State<_ListaRemota<T>> {
  List<T> _itens = [];
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _atualizar();
  }

  Future<void> _atualizar() async {
    try {
      final itens = await widget.carregar();
      if (!mounted) return;
      setState(() {
        _itens = itens;
        _erro = null;
        _carregando = false;
      });
    } on SessaoExpiradaException {
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = e.toString();
        _carregando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final aviso = _erro ?? (_itens.isEmpty ? widget.vazio : null);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.titulo),
        backgroundColor: const Color(0xFF006633),
        foregroundColor: Colors.white,
        actions: [
          if (widget.aoExportar != null && _erro == null && _itens.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.share),
              tooltip: 'Exportar CSV',
              onPressed: () => widget.aoExportar!(_itens),
            ),
        ],
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _atualizar,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  if (aviso != null)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(aviso, textAlign: TextAlign.center),
                    ),
                  if (_erro == null)
                    for (final i in _itens) widget.item(context, i),
                ],
              ),
            ),
    );
  }
}