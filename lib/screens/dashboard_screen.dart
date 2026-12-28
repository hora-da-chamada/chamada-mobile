import 'package:flutter/material.dart';
import 'package:chamada_ufam/models/usuario_model.dart';
import 'package:chamada_ufam/models/sessao_chamada_model.dart';
import 'package:chamada_ufam/services/session_service.dart';
import 'package:chamada_ufam/services/sessao_chamada_service.dart';
import 'package:chamada_ufam/services/presenca_service.dart';
import 'package:chamada_ufam/screens/login_screen.dart';
import 'package:chamada_ufam/screens/sessao_professor_screen.dart';
import 'package:chamada_ufam/screens/historico_screen.dart';
import 'package:chamada_ufam/screens/cadastro_screen.dart';

const _verde = Color(0xFF006633);

class DashboardScreen extends StatefulWidget {
  final Usuario usuario;

  const DashboardScreen({super.key, required this.usuario});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _sessaoService = SessaoChamadaService();
  late Future<List<SessaoChamada>> _futureSessoes;

  bool get _ehProfessor => widget.usuario.tipo == 'PROFESSOR';

  @override
  void initState() {
    super.initState();
    _carregarSessoes();
  }

  void _carregarSessoes() {
    setState(() {
      _futureSessoes = _ehProfessor
          ? _sessaoService.listarMinhasSessoes(widget.usuario.token)
          : _sessaoService.listarSessoesAtivas(widget.usuario.token);
    });
  }

  String _hora(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  Future<void> _fazerLogout() async {
    await SessionService().clearSession();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _tratarErro(Object e) {
    if (!mounted) return;
    if (e.toString().contains('SESSAO_EXPIRADA')) {
      _fazerLogout();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.toString().replaceAll('Exception: ', '')),
        backgroundColor: Colors.red,
      ),
    );
  }

  /// Abre uma tela e recarrega as chamadas na volta.
  Future<void> _abrirTela(Widget tela) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => tela));
    if (mounted) _carregarSessoes();
  }

  Future<void> _abrirSessaoProfessor(SessaoChamada sessao) => _abrirTela(
        SessaoProfessorScreen(sessao: sessao, token: widget.usuario.token),
      );

  Future<void> _abrirNovaChamada() async {
    final controller = TextEditingController();
    final disciplina = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nova chamada'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Nome da disciplina',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('ABRIR'),
          ),
        ],
      ),
    );
    if (disciplina == null || disciplina.isEmpty) return;

    try {
      final sessao = await _sessaoService.abrirSessao(
          disciplina, widget.usuario.token);
      if (!mounted) return;
      await _abrirSessaoProfessor(sessao);
    } catch (e) {
      _tratarErro(e);
    }
  }

  void _mostrarDialogoPresenca(SessaoChamada sessao) {
    final pinController = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    bool enviando = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text('Registar Presença: ${sessao.disciplina}'),
          content: TextField(
            controller: pinController,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: const InputDecoration(
              labelText: 'PIN de Acesso',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed:
                  enviando ? null : () => Navigator.pop(dialogContext),
              child: const Text('CANCELAR'),
            ),
            ElevatedButton(
              onPressed: enviando
                  ? null
                  : () async {
                      setDialogState(() => enviando = true);
                      try {
                        await PresencaService().registrarPresenca(
                          sessao.id,
                          pinController.text,
                          widget.usuario.token,
                        );
                        if (!dialogContext.mounted) return;
                        Navigator.pop(dialogContext);
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Presença registada com sucesso!'),
                            backgroundColor: _verde,
                          ),
                        );
                      } catch (e) {
                        if (!dialogContext.mounted) return;
                        setDialogState(() => enviando = false);
                        if (e.toString().contains('SESSAO_EXPIRADA')) {
                          Navigator.pop(dialogContext);
                        }
                        _tratarErro(e);
                      }
                    },
              child: enviando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('CONFIRMAR'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuario = widget.usuario;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Painel'),
        backgroundColor: _verde,
        foregroundColor: Colors.white,
        actions: [
          if (_ehProfessor) ...[
            IconButton(
              icon: const Icon(Icons.history),
              tooltip: 'Histórico',
              onPressed: () =>
                  _abrirTela(HistoricoScreen(token: usuario.token)),
            ),
            IconButton(
              icon: const Icon(Icons.person_add),
              tooltip: 'Novo professor',
              onPressed: () =>
                  _abrirTela(CadastroScreen(tokenProfessor: usuario.token)),
            ),
          ],
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
            onPressed: _carregarSessoes,
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            tooltip: 'Sair',
            onPressed: _fazerLogout,
          ),
        ],
      ),
      floatingActionButton: _ehProfessor
          ? FloatingActionButton.extended(
              onPressed: _abrirNovaChamada,
              backgroundColor: _verde,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Nova chamada'),
            )
          : null,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _verde,
                  child: Text(
                    usuario.nome.isNotEmpty
                        ? usuario.nome[0].toUpperCase()
                        : 'U',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(usuario.nome),
                subtitle: Text(
                    '${usuario.tipo}, matrícula ${usuario.matricula}'),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _ehProfessor
                  ? 'As minhas chamadas ativas'
                  : 'Chamadas disponíveis',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(child: _listaDeSessoes()),
          ],
        ),
      ),
    );
  }

  Widget _listaDeSessoes() {
    return FutureBuilder<List<SessaoChamada>>(
      future: _futureSessoes,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          final erro = snapshot.error.toString();
          if (erro.contains('SESSAO_EXPIRADA')) {
            WidgetsBinding.instance
                .addPostFrameCallback((_) => _fazerLogout());
            return const Center(child: Text('Sessão expirada. A sair...'));
          }
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(erro, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _carregarSessoes,
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          );
        }

        final sessoes = snapshot.data ?? [];
        if (sessoes.isEmpty) {
          return Center(
            child: Text(
              _ehProfessor
                  ? 'Você não tem chamadas ativas. Toque em "Nova chamada".'
                  : 'Nenhuma chamada ativa no momento.',
              textAlign: TextAlign.center,
            ),
          );
        }

        return ListView.builder(
          itemCount: sessoes.length,
          itemBuilder: (context, index) {
            final sessao = sessoes[index];
            final inicio = 'Início: ${_hora(sessao.dataHoraInicio)}';
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const Icon(Icons.class_, color: _verde, size: 36),
                title: Text(sessao.disciplina),
                subtitle: Text(
                  _ehProfessor
                      ? '$inicio\nPIN: ${sessao.codigoAcesso ?? '—'}'
                      : 'Prof: ${sessao.professorNome}\n$inicio',
                ),
                isThreeLine: true,
                trailing: ElevatedButton(
                  onPressed: () => _ehProfessor
                      ? _abrirSessaoProfessor(sessao)
                      : _mostrarDialogoPresenca(sessao),
                  child: Text(_ehProfessor ? 'VER' : 'REGISTAR'),
                ),
              ),
            );
          },
        );
      },
    );
  }
}