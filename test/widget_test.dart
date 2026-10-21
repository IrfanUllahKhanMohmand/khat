import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khat/data/letter_repository.dart';
import 'package:khat/domain/entities/pashto_letter.dart';
import 'package:khat/main.dart';
import 'package:khat/presentation/pages/home_page.dart';
import 'package:khat/presentation/pages/trace_page.dart';

class _SeedRepository implements LetterRepository {
  @override
  Future<List<PashtoLetter>> loadAll() async {
    return const [
      PashtoLetter(
        glyph: 'ا',
        latin: 'alef',
        pashtoName: 'الف',
        pashtoOnly: false,
      ),
      PashtoLetter(
        glyph: 'ښ',
        latin: 'xshin',
        pashtoName: 'ښین',
        pashtoOnly: true,
      ),
    ];
  }
}

void main() {
  test('marks the extra Pashto letters', () {
    final letter = PashtoLetter.fromJson({
      'glyph': 'ښ',
      'latin': 'xshin',
      'pashtoName': 'ښین',
      'pashtoOnly': true,
    });
    expect(letter.pashtoOnly, isTrue);
  });

  testWidgets('lists letters and opens the trace screen', (tester) async {
    await tester.pumpWidget(const KhatApp());
    await tester.pumpAndSettle();

    expect(find.text('خط'), findsOneWidget);
    expect(find.textContaining('ټ'), findsWidgets);
    expect(find.textContaining('Practised 0 of'), findsOneWidget);

    await tester.tap(find.textContaining('ښ'));
    await tester.pumpAndSettle();

    expect(find.byType(TracePage), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.text('Draw over the letter with your finger.'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(TracePage))),
      TextDirection.rtl,
    );
  });

  testWidgets('marks a letter as practised', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          repository: _SeedRepository(),
          initialPractised: {'ښ'},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Practised 1 of 2'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });
}
