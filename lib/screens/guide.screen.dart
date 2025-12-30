import 'package:flutter/material.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guía de categorías'),
      ),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Descripción de categorías',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 12),
            Text('- Malogrado: castaña con daño evidente o moho.'),
            SizedBox(height: 8),
            Text('- Rancio: castaña con olor o sabor alterado.'),
            SizedBox(height: 8),
            Text('- Con ojos: castaña con brotes o perforaciones.'),
            SizedBox(height: 8),
            Text('- Impecable: castaña sin defectos visibles.'),
          ],
        ),
      ),
    );
  }
}


