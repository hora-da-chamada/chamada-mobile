import 'package:flutter/material.dart';
import 'package:chamada_ufam/core/network/api_exception.dart';
import 'package:chamada_ufam/screens/dashboard_screen.dart';
import 'package:chamada_ufam/screens/login_screen.dart';
import 'package:chamada_ufam/services/session_service.dart';
import 'package:chamada_ufam/services/usuario_service.dart';

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  @override
  void initState() {
    super.initState();
    _decidirDestino();
  }

  Future<void> _decidirDestino() async {
    final sessao = SessionService();
    Widget destino = const LoginScreen();

    try {
      final salvo = await sessao.getUser();
      final token = salvo?.token;
      if (salvo != null && token != null) {
        try {
          final atual = await UsuarioService().buscarUsuarioAtual(token);
          await sessao.saveUser(atual);
          destino = DashboardScreen(usuario: atual);
        } on SessaoExpiradaException {
          await sessao.clearSession();
        } catch (_) {
          destino = DashboardScreen(usuario: salvo); 
        }
      }
    } catch (_) {
      try {
        await sessao.clearSession();
      } catch (_) {}
    }

    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => destino));
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.school, size: 80, color: Color(0xFF006633)),
            SizedBox(height: 24),
            CircularProgressIndicator(color: Color(0xFF006633)),
            SizedBox(height: 16),
            Text('Conectando ao servidor…', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}