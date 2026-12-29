import 'package:flutter/material.dart';
import 'package:chamada_ufam/screens/inicio_screen.dart';
import 'dart:async';
import 'package:chamada_ufam/core/network/acordar_servidor.dart';


void main() {
  unawaited(acordarServidor());
  runApp(const UFAMChamadaApp());
}

class UFAMChamadaApp extends StatelessWidget {
  const UFAMChamadaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UFAM Chamada',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006633)),
        useMaterial3: true,
      ),
      home: const InicioScreen(),
    );
  }
}