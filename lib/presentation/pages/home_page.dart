import 'package:flutter/material.dart';

import '../../data/letter_repository.dart';
import '../../domain/entities/pashto_letter.dart';
import 'trace_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    this.repository = const LetterRepository(),
  });

  final LetterRepository repository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('خط')),
      body: FutureBuilder<List<PashtoLetter>>(
        future: repository.loadAll(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Letters could not be opened.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final letters = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Tap a letter to trace it. The ones marked Pashto are extra '
                'letters beyond Arabic and Urdu.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final letter in letters)
                    ActionChip(
                      label: Text(
                        '${letter.glyph}  ${letter.latin}',
                        style: const TextStyle(fontSize: 18),
                      ),
                      avatar: letter.pashtoOnly
                          ? const Icon(Icons.star, size: 16)
                          : null,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => TracePage(letter: letter),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
