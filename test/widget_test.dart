import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chamada_ufam/screens/login_screen.dart';

void main() {
  testWidgets('Tela de login mostra título, campos e botão', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('UFAM Chamada'), findsOneWidget);
    expect(find.text('ENTRAR'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });
}