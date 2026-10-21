import 'package:flutter/material.dart';

import '../../data/letter_repository.dart';
import '../../domain/entities/pashto_letter.dart';
import 'trace_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.repository = const LetterRepository(),
    this.initialPractised = const {},
  });

  final LetterRepository repository;
  final Set<String> initialPractised;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final Future<List<PashtoLetter>> _load = widget.repository.loadAll();
  late final Set<String> _practised = {...widget.initialPractised};

  Future<void> _openTrace(PashtoLetter letter) async {
    final practised = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (context) => TracePage(letter: letter)),
    );
    if (practised == true) {
      setState(() => _practised.add(letter.glyph));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('خط')),
      body: FutureBuilder<List<PashtoLetter>>(
        future: _load,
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
              const SizedBox(height: 12),
              Text(
                'Practised ${_practised.length} of ${letters.length}',
                style: Theme.of(context).textTheme.titleSmall,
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
                      avatar: _practised.contains(letter.glyph)
                          ? const Icon(Icons.check_circle, size: 16)
                          : letter.pashtoOnly
                              ? const Icon(Icons.star, size: 16)
                              : null,
                      onPressed: () => _openTrace(letter),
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
