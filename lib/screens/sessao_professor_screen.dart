import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:chamada_ufam/models/presenca_model.dart';
import 'package:chamada_ufam/models/sessao_chamada_model.dart';
import 'package:chamada_ufam/services/sessao_chamada_service.dart';
import 'package:chamada_ufam/core/export/csv_presencas.dart';

class SessaoProfessorScreen extends StatefulWidget {
  final SessaoChamada sessao;
  final String? token;

  const SessaoProfessorScreen({super.key, required this.sessao, required this.token});

  @override
  State<SessaoProfessorScreen> createState() => _SessaoProfessorScreenState();
}

class _SessaoProfessorScreenState extends State<SessaoProfessorScreen> {
  static const _verde = Color(0xFF006633);

  final _service = SessaoChamadaService();
  Timer? _timer;
  List<Presenca> _presencas = [];
  bool _carregando = true;
  bool _encerrando = false;
  bool _encerrada = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _carregar(silencioso: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _hora(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  Future<void> _carregar({bool silencioso = false}) async {
    if (!silencioso) setState(() => _carregando = true);
    try {
      final lista = await _service.listarPresencas(widget.sessao.id, widget.token);
      if (!mounted) return;
      setState(() {
        _presencas = lista;
        _erro = null;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (e.toString().contains('SESSAO_EXPIRADA')) {
        Navigator.pop(context); // o painel detecta a sessão expirada e volta ao login
        return;
      }
      setState(() {
        _erro = e.toString().replaceAll('Exception: ', '');
        _carregando = false;
      });
    }
  }

  Future<void> _encerrar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Encerrar chamada?'),
        content: const Text(
            'Depois de encerrada, nenhum aluno poderá registar presença nesta sessão.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('ENCERRAR'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;

    setState(() => _encerrando = true);
    try {
      await _service.encerrarSessao(widget.sessao.id, widget.token);
      _timer?.cancel();
      await _carregar(silencioso: true); // lista final de presentes
      if (!mounted) return;
      setState(() {
        _encerrando = false;
        _encerrada = true;
      });
    } catch (e) {
      if (!mounted) return;
      if (e.toString().contains('SESSAO_EXPIRADA')) {
        Navigator.pop(context);
        return;
      }
      setState(() => _encerrando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pin = widget.sessao.codigoAcesso ?? '----';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.sessao.disciplina),
        backgroundColor: _verde,
        foregroundColor: Colors.white,
        actions: [
          if (!_encerrada)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Atualizar',
              onPressed: () => _carregar(),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      _encerrada ? 'CHAMADA ENCERRADA' : 'PIN DA CHAMADA',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          pin,
                          style: TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 8,
                            color: _encerrada ? Colors.grey : _verde,
                          ),
                        ),
                        if (!_encerrada)
                          IconButton(
                            icon: const Icon(Icons.copy),
                            tooltip: 'Copiar PIN',
                            onPressed: () async {
                              await Clipboard.setData(ClipboardData(text: pin));
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('PIN copiado')),
                              );
                            },
                          ),
                      ],
                    ),
                    Text('Início: ${_hora(widget.sessao.dataHoraInicio)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Presentes (${_presencas.length})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (_erro != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(_erro!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 8),
            Expanded(child: _listaDePresentes()),
            const SizedBox(height: 8),
                        if (_encerrada) ...[
              if (_presencas.isNotEmpty) ...[
                OutlinedButton.icon(
                  onPressed: () => exportarPresencas(widget.sessao, _presencas),
                  icon: const Icon(Icons.share),
                  label: const Text('EXPORTAR CSV'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('VOLTAR AO PAINEL'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _verde,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ] else
              ElevatedButton.icon(
                onPressed: _encerrando ? null : _encerrar,
                icon: const Icon(Icons.stop_circle_outlined),
                label: Text(_encerrando ? 'ENCERRANDO...' : 'ENCERRAR CHAMADA'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _listaDePresentes() {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_presencas.isEmpty) {
      return const Center(
        child: Text(
          'Nenhum aluno registou presença ainda.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    return ListView.builder(
      itemCount: _presencas.length,
      itemBuilder: (context, index) {
        final p = _presencas[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _verde,
              child: Text(
                p.nomeAluno.isNotEmpty ? p.nomeAluno[0].toUpperCase() : '?',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(p.nomeAluno),
            subtitle: Text('Registado às ${_hora(p.dataHoraRegistro)}'),
          ),
        );
      },
    );
  }
}