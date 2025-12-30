import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de clasificaciones'),
      ),
      body: const Center(
        child: Text(
          'Aquí se mostrará el historial de muestras clasificadas '
          'con sus categorías y fechas.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}


