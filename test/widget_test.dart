import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khat/domain/entities/pashto_letter.dart';
import 'package:khat/main.dart';
import 'package:khat/presentation/pages/trace_page.dart';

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
}
