import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class PromptsScreen extends StatelessWidget {
  const PromptsScreen({super.key});

  static const _promptsUrl =
      'https://github.com/saicharunya22k24-collab/pet-01/blob/main/pet_health_30_prompts.md';

  Future<void> _openPrompts() async {
    final uri = Uri.parse(_promptsUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('30 Prompts')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.description_outlined, size: 64),
              const SizedBox(height: 16),
              const Text(
                '30 Prompts & Starter Code',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Open the project prompts and starter code on GitHub.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _openPrompts,
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open 30 Prompts'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
