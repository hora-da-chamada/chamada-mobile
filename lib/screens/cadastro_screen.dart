import 'package:flutter/material.dart';
import 'package:chamada_ufam/services/usuario_service.dart';
import 'package:chamada_ufam/services/session_service.dart';
import 'package:chamada_ufam/screens/dashboard_screen.dart';
class CadastroScreen extends StatefulWidget {
  final String? tokenProfessor;

  const CadastroScreen({super.key, this.tokenProfessor});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  static const _verde = Color(0xFF006633);

  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _matriculaController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarController = TextEditingController();
  final _service = UsuarioService();

  bool _carregando = false;

  bool get _criandoProfessor => widget.tokenProfessor != null;

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _matriculaController.dispose();
    _senhaController.dispose();
    _confirmarController.dispose();
    super.dispose();
  }

  Future<void> _criarConta() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _carregando = true);
    try {
      final email = _emailController.text.trim();
      final senha = _senhaController.text;

      await _service.cadastrar(
        nome: _nomeController.text.trim(),
        email: email,
        matricula: _matriculaController.text.trim(),
        senha: senha,
        tokenProfessor: widget.tokenProfessor,
      );

      if (_criandoProfessor) {
        _voltarAoPainel();
      } else {
        await _entrar(email, senha);
      }
    } catch (e) {
      if (!mounted) return;
      _avisar(e.toString().replaceAll('Exception: ', ''), cor: Colors.red);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _voltarAoPainel() {
    if (!mounted) return;
    _avisar('Conta de professor criada', cor: _verde);
    Navigator.pop(context);
  }

  Future<void> _entrar(String email, String senha) async {
    final usuario = await _service.login(email, senha);
    await SessionService().saveUser(usuario);

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => DashboardScreen(usuario: usuario)),
      (route) => false,
    );
  }

  void _avisar(String mensagem, {required Color cor}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem), backgroundColor: cor),
    );
  }

  Widget _campo(
    TextEditingController controller,
    String rotulo,
    IconData icone, {
    required FormFieldValidator<String> validador,
    bool senha = false,
    TextInputType? teclado,
    TextCapitalization capitalizacao = TextCapitalization.none,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: senha,
        keyboardType: teclado,
        textCapitalization: capitalizacao,
        validator: validador,
        decoration: InputDecoration(
          labelText: rotulo,
          prefixIcon: Icon(icone),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  String? _obrigatorio(String? v, String mensagem) =>
      (v == null || v.trim().isEmpty) ? mensagem : null;

  String? _validarEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Informe o e-mail';
    if (!v.contains('@')) return 'E-mail inválido';
    return null;
  }

  String? _validarSenha(String? v) {
    if (v == null || v.isEmpty) return 'Informe a senha';
    if (v.length < 8) return 'A senha deve ter pelo menos 8 caracteres';
    if (v.length > 72) return 'A senha deve ter no máximo 72 caracteres';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_criandoProfessor ? 'Novo professor' : 'Criar conta'),
        backgroundColor: _verde,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _campo(_nomeController, 'Nome completo', Icons.person,
                        capitalizacao: TextCapitalization.words,
                        validador: (v) => _obrigatorio(v, 'Informe o nome')),
                    _campo(_emailController, 'E-mail Institucional', Icons.email,
                        teclado: TextInputType.emailAddress,
                        validador: _validarEmail),
                    _campo(_matriculaController, 'Matrícula', Icons.badge,
                        validador: (v) =>
                            _obrigatorio(v, 'Informe a matrícula')),
                    _campo(_senhaController, 'Senha (8 a 72 caracteres)',
                        Icons.lock,
                        senha: true, validador: _validarSenha),
                    _campo(_confirmarController, 'Confirmar senha',
                        Icons.lock_outline,
                        senha: true,
                        validador: (v) => v != _senhaController.text
                            ? 'As senhas não coincidem'
                            : null),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _carregando ? null : _criarConta,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _verde,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _carregando
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Text(
                              'CRIAR CONTA',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}