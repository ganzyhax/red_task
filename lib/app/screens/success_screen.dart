import 'package:flutter/material.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Готово')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 96,
                semanticLabel: 'Success',
              ),
              const SizedBox(height: 16),
              const Text(
                'Павербанк выдан. Спасибо!',
                style: TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  // Replace with real app link or deep link to app store
                },
                child: const Text('Открыть приложение'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
