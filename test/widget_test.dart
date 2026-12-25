import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chamada_ufam/screens/cadastro_screen.dart';
import 'package:chamada_ufam/screens/login_screen.dart';

void main() {
  testWidgets('Tela de login mostra título, campos e botões', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('UFAM Chamada'), findsOneWidget);
    expect(find.text('ENTRAR'), findsOneWidget);
    expect(find.text('Criar conta de aluno'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('Tela de cadastro mostra os cinco campos e o botão', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CadastroScreen()));

    expect(find.byType(TextFormField), findsNWidgets(5));
    expect(find.text('CRIAR CONTA'), findsOneWidget);
  });
}